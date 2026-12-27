// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The MOVE of a FIXED-POINT numeric value to an elementary numeric receiver with a native carrier, as EMIT-TREE nodes.
/// The statement is one assignment of <c>FixedPointStore.Store(unscaled, scale, profile, Truncation)</c>: a numeric sender's value (§2023:14.9.25.4 GR6d.2) aligned by
/// decimal point with zero fill or truncation on either end, as GR6d's closing paragraph sends to 14.6.8 (§2023:14.6.8.2 GR4), narrowed to the receiver's carrier
/// (<see cref="NumValue.NarrowedCarrier"/>), built from <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every member. It is
/// <c>ElementaryMoveConverter.Convert</c>'s numeric arm for these operands, as nodes.
/// <para><b>What it converts.</b> A receiver that is an elementary numeric data item of a fixed-point picture held in a native carrier (<c>long</c> up to 18 digits,
/// <c>Int128</c> past them, <c>ulong</c> for an unsigned 8-byte binary item; not floating-point, not stored as its character image, not an unsigned 16-byte binary item),
/// and a sender that is a numeric data item of the same kind or a fixed-point one stored as its character image (<see cref="NumValue.OfImage"/>), a fixed-point numeric literal, or a fill that sends a number (§2023:14.9.25.4 GR6d.3.b: a digit-only <c>ALL literal</c>
/// or a figurative constant whose character is a digit; <c>ElementaryMoveConverter.FillNumber</c> decides it once for both paths), the figurative constant ZERO, or an alphanumeric or
/// national literal or elementary item held in its own carrier, read as an unsigned integer (§2023:14.9.25.4 GR6d.3). Also GR6c's same-usage copy between two
/// floating-point items held in their native carriers (<see cref="SameUsageFloat"/>), and a numeric-edited receiver in each of its forms (<see cref="EditedImage"/>): edited by
/// its fixed-point mask or its LOCALE picture (<see cref="Edited"/>) or as a floating-point edited item (<see cref="FloatEdited"/>), its PICTURE EDITING rules included
/// (<see cref="EditMaskTable"/>), from every sender below, an alphanumeric one read as an unsigned integer (GR5), and a fill that sends a number; a fill that sends none fills it
/// unedited (<see cref="EditedFill"/>). A numeric-edited sender held in its own carrier is the value de-editing establishes
/// (<see cref="DeEdited"/>), and a floating-point sender of another usage than the receiver's, held in its native carrier, is its binary64 value (<see cref="FloatSent"/>),
/// landed at a fixed-point or edited receiver's scale (<see cref="Landed"/>) or stored into a floating-point one (<see cref="FloatStored"/>). A floating-point
/// literal is the fixed-point value it writes (<see cref="Literal"/>), and a floating-point edited sender its exact standard decimal value (<see cref="DecimalSent"/>), which each of
/// the three receivers takes on its own decimal overload. A refusal of any other numeric MOVE leaves it to <see cref="MoveEmitter"/>'s other stores: a computed
/// sender to <see cref="ComputedNumericMove"/>, and the rest (such as a floating-point item stored as its image, which is reached only through a window or a
/// view) to <c>ElementaryMoveConverter.Convert</c>. A refusal means that and never another meaning.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1 identifies the sending operand before the receiving one; when both identify at run time the stored value is evaluated into a
/// local first, as <see cref="PlaceIdentification.SenderFirst"/> writes it, and otherwise the order is unobservable.</para>
/// </summary>
internal static class NumericMove
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly MethodRef Store = RuntimeRefs.FixedPointStore.Store_Int128_Int32_RefNumProfile_CobolRounding;
    private static readonly MethodRef DigitMagnitude = RuntimeRefs.NumericText.DigitMagnitude_String;
    private static readonly MethodRef StoreUnsigned = RuntimeRefs.FixedPointStore.StoreU;
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly MethodRef FromAlphanumericSending = RuntimeRefs.NumericText.FromAlphanumericSending;
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    private static readonly PrimitiveType Double = new(Primitive.Double);

    private static readonly MethodRef StoreDecimal = RuntimeRefs.FixedPointStore.Store_CobolDec_RefNumProfile_CobolRounding;

    /// <summary>The fill of an alphanumeric figurative constant or an <c>ALL literal</c> holding a non-digit into an elementary numeric receiver (<see cref="MoveKind.FigurativeToNumericImage"/>,
    /// the pre-2023 construct §2023:14.9.25.3 SR5 removed, permitted through 2014 by Annex E.2 item 1): the fill characters repeated to the receiver's width
    /// (§2023:8.3.3.6.4 GR2) are its character image, stored as they are into a receiver that holds its image, and decoded through the item's own byte form
    /// (<see cref="NumValue.CarrierOfImage(EmitBuilder, PlaceTree, EmitExpr, DataItem)"/>) into a native carrier, fixed-point or floating-point: the value its storage bytes would hold if the fill characters were laid over them, the
    /// deterministic one of the undefined result (§1985:VI.6.4.7). A receiver whose operand is not numeric takes the loud statement that names
    /// <paramref name="fillCite"/>, the rule the sender's provenance blames. MoveClassifier gives this kind only to those two senders: any other is a drift of the two, and throws.</summary>
    public static EmitStmt BuildFillImage(EmitContext ctx, Place target, BoundOperand sender, string fillCite)
    {
        var tree = ctx.RequiredTree("NumericMove");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        int width = target.Item.ImageWidth;
        EmitExpr image = sender switch
        {
            BoundFigurative { Kind: 'S' or 'Q' or 'H' or 'L' } f =>
                b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, PicCategory.Alphanumeric)), b.Constant(Int, width)),
            BoundAllLiteral { IsDigitOnly: false } all => LongText.Repeated(b, all.Literal, width),
            _ => throw new InvalidOperationException($"MoveKind.FigurativeToNumericImage with a non-fill source ({sender.GetType().Name}): MoveClassifier and this store have drifted"),
        };
        if (PlaceFacts.HoldsNumericImage(target)) return tree.Places.Write(target, image);
        if (target.Item.OperandPic is not { Category: PicCategory.Numeric })
            return EmitText.LoudStmt(b, $"MOVE of {fillCite} into the numeric item '{target.Item.CobolName}' without image-backed storage (a Tier-A "
                + "shared-storage receiver has no character image to fill)");
        var carrier = NumValue.CarrierOfImage(b, tree.Places, image, target.Item)
            ?? throw new InvalidOperationException($"the carrier of the numeric item '{target.Item.CobolName}' decoded from a fill image has no tree");
        return tree.Places.Write(target, carrier);
    }

    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly CtorRef StringOfFill = new(new PrimitiveType(Primitive.String), [Char, new PrimitiveType(Primitive.Int32)]);

    /// <summary>The statement that stores <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class or a place has no tree.</summary>
    /// <param name="ctx">The unit being emitted.</param>
    /// <param name="target">The receiving item.</param>
    /// <param name="sender">The sending operand.</param>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    /// <param name="statement">The store, null when the answer is false.</param>
    public static bool TryBuild(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (SameUsageFloat(target, sender) is var (from, floatCarrier))
        {
            if (!tree.Places.TryRead(from, out var content) || content.Type is not PrimitiveType { Kind: var kind } || kind != floatCarrier.Kind) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, content, floatCarrier,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (FloatReceiverCarrier(target) is { } floatReceiver)
        {
            // A floating-point item's conversion keeps the sign of its zero. Any other sender that can be a negative zero is stored by its sign too:
            // ElementaryMoveConverter's floating-point arm reads the value and the sign from one capture.
            var sent = FloatSent(b, tree.Places, sender, target.Item);
            if (sent is null && SendersSignStore.CanSendNegativeZero(sender)) return false;
            var converted = sent is { } real ? FloatStored(b, real, floatReceiver)
                : FixedPointSender(ctx, b, tree.Places, sender, target.Item) is { } fixedPoint ? FloatOf(b, fixedPoint, sender, floatReceiver)
                : DecimalSent(ctx, b, tree.Places, sender) is { } exact ? DecimalStoredAsFloat(b, exact, floatReceiver)
                : null;
            if (converted is null) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, converted, floatReceiver,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (IsEditedReceiver(target))
        {
            if ((EditedFill(ctx, b, sender, target.Item) ?? EditedImage(ctx, b, tree.Places, sender, target.Item)) is not { } image) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, Text,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        bool imageReceiver = ImageReceiverCarrier(target) is not null;
        if ((ReceiverCarrier(target) ?? ImageReceiverCarrier(target)) is not { } carrier || !tree.Places.TryProfile(target.Item, out var profile)) return false;
        if (imageReceiver && SendersSignStore.IsContentCopy(sender, target.Item))
        {
            var sent = ((BoundFieldOperand)sender).Place;
            if (!NumValue.IsImagePlace(sent)) return false;
            var copy = ContentCopy(b, tree.Places, sent);
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, copy, Text,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (imageReceiver && SendersSignStore.KeepsSendersSign(sender, target.Item))
        {
            if (SendersSignStored(ctx, b, tree.Places, sender, target.Item, profile, carrier) is not { } signed) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, signed, Text,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        var stored = Sent(ctx, b, tree.Places, sender, target.Item) is { } value ? Stored(b, value, profile, carrier)
            : FloatSent(b, tree.Places, sender, target.Item) is { } sentReal
                ? NumValue.Narrowed(b, new NumNodes(b).StoreReal(sentReal, SentKind(sender), profile, CobolRounding.Truncation, raise: false), carrier)
            : DecimalSent(ctx, b, tree.Places, sender) is { } decimalValue ? DecimalStored(b, decimalValue, profile, carrier)
            : null;
        if (stored is null) return false;
        var form = tree.Places.CarrierForm(target, stored);
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, form, form.Type,
            v => tree.Places.TryWrite(target, v, out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>A signed DISPLAY, NATIONAL or PACKED-DECIMAL item moved to one of its own description is a copy of its content (§2014:14.9.24.3 GR6c, §2023:14.9.25.4 GR6c: "the data in the sending operand is
    /// transferred to the receiving data item without change"; <see cref="SendersSignStore.IsContentCopy"/>), so a negative zero, a digit with no over-punch and a sign nibble another system wrote arrive as they
    /// are. The read is the checked sending read of §2023:14.6.13.2 GR2 (<c>NumericImage.SendingImage</c>).</summary>
    public static EmitExpr ContentCopy(EmitBuilder b, PlaceTree places, Place from) =>
        b.Call(RuntimeRefs.NumericImage.SendingImage, null, places.Read(from), places.Profile(from.Item));

    /// <summary>The carrier a fixed-point receiver stored as its character image narrows its store to before encoding it (a leaf of a group the program uses as a
    /// whole): <see cref="NumValue.NarrowedCarrier"/>'s, as for a native receiver (<see cref="NativeCarrier"/>). Null for any other receiver,
    /// including a place that is not a member, a table element or a view window with no coding of its own (<see cref="RedefViewPlace"/>). The sign holder
    /// that keeps the sender's sign stores through <see cref="SendersSignStored"/>.</summary>
    private static PrimitiveType? ImageReceiverCarrier(Place target) =>
        target is MemberPlace or DynTablePlace or RedefViewPlace { Coding: null }
        && target.Item is { IsGroup: false, StoreAsImage: true, Pic: { Category: PicCategory.Numeric, IsFloat: false, LocaleEdit: null } pic }
            ? NumValue.NarrowedCarrier(pic)
            : null;

    /// <summary>The sign is the sending operand's (§2023:14.9.25.4 GR6d.2.a; §1985:VI.6.19.4 GR4b.1: "When a signed numeric item is the receiving item, the sign of the sending
    /// operand is placed in the receiving item"; <c>SendersSignStore.KeepsSendersSign</c>), <c>ElementaryMoveConverter.Convert</c>'s sign holder arm as nodes:
    /// the narrowed store encoded by <c>NumericImage.FormatImageSendersSign</c>, which writes a zero result with the sender's sign. The sign is read before the store
    /// truncates, from the one read of the sender (§1985:VI.6.19.4 GR2: an operand "is evaluated only once"), captured by a var pattern, <c>(sender is var __sgN ? store :
    /// default!)</c>, which both the store and the sign test read: a negative literal is negative with no capture; an image-carried sign holder's captured image is
    /// decoded by the windowed reader (<see cref="NumValue.Decoded"/>) and its sign is the one its characters or its sign nibble carry (<c>ZonedImage.ImageIsNegative</c>, a negative zero's included);
    /// every other sender's captured value is tested by <c>NumericImage.IsNegative</c> of its carrier. Null, which leaves the MOVE to the caller's other stores,
    /// for a sender <see cref="Sent"/> has no node value for.</summary>
    private static EmitExpr? SendersSignStored(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target, EmitExpr profile, PrimitiveType carrier)
    {
        EmitExpr Store(NumValue value, EmitExpr negative)
        {
            var narrowed = Stored(b, value, profile, carrier);
            return b.Call(RuntimeRefs.NumericImage.FormatImageSendersSign, null, NumValue.Widened(b, narrowed) ?? narrowed, negative, profile);
        }
        EmitExpr Captured(EmitExpr read, PrimitiveType type, Func<EmitExpr, EmitExpr> store)
        {
            var held = b.NewLocal(ctx.Names.Next(NameStems.SenderHeld), type);
            return b.Conditional(b.IsPattern(read, b.VarPattern(), held), store(b.Load(b.LocalAt(held))), b.Default(Text));
        }
        switch (sender)
        {
            case BoundNumericLiteral literal:   // SenderMayBeNegative admitted it: it is written with a minus sign
                return Literal(b, literal.Text) is { } value ? Store(value, b.Constant(Bool, true)) : null;
            case BoundFieldOperand { Place: not TableAllPlace and var place } when SendersSignStore.HoldsNegativeZero(place.Item):
                if (!NumValue.IsImagePlace(place) || place.Item is not { StoreAsImage: true, Pic: not null } held
                    || !places.TryRead(place, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }
                    || !places.TryProfile(held, out var senderProfile)) return null;
                if (NumValue.ResultCarrier(image, held) is { } result)   // reading a function's result changes nothing, so its value and its sign are read one after the other
                    return Store(NumValue.Decoded(b, image, held, senderProfile, SendingRef.MoveToNumeric), b.Call(RuntimeRefs.FunctionResult.IsNegative, null, result, senderProfile));
                return Captured(image, Text, h =>
                    Store(NumValue.Decoded(b, h, held, senderProfile, SendingRef.MoveToNumeric), b.Call(RuntimeRefs.ZonedImage.ImageIsNegative, null, h, senderProfile)));
            default:
                if (Sent(ctx, b, places, sender, target) is not { } sent || IsNegativeOf(sent.Unscaled.Type) is not { } isNegative) return null;
                return Captured(sent.Unscaled, (PrimitiveType)sent.Unscaled.Type, h => Store(sent with { Unscaled = h }, b.Call(isNegative, null, h)));
        }
    }

    /// <summary>The <c>NumericImage.IsNegative</c> overload of a sending value's integer carrier; null for any other type.</summary>
    private static MethodRef? IsNegativeOf(EmitType type) => type switch
    {
        PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.NumericImage.IsNegative_Int64,
        PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.NumericImage.IsNegative_Int128,
        PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.NumericImage.IsNegative_UInt64,
        PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.NumericImage.IsNegative_UInt128,
        _ => null,
    };

    /// <summary>§2023:14.9.25.4 GR6c's same-usage copy: "When the receiving data item is described with the same usage specification as the sending operand, the data in
    /// the sending operand is transferred to the receiving data item without change". Between two floating-point items of one usage held in their native carriers
    /// (<c>float</c> or <c>double</c>), the receiver takes the sender's content on its own carrier, with no widening that would quiet a signaling NaN
    /// (<c>ElementaryMoveConverter.Convert</c>'s same-usage arm, <c>NumericRenderer.FloatCarrier</c> of a native item). The sender's place and the carrier, or null: an
    /// item stored as its image (an endianness re-encoding, a window) and a read the §2023:14.6.13.2 GR3 rule would check are not of this shape (null).</summary>
    private static (Place From, PrimitiveType Carrier)? SameUsageFloat(Place target, BoundOperand sender) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, Pic: { IsFloat: true } receiving }
        && sender is BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
        && field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic: { IsFloat: true } sending }
        && sending.Usage == receiving.Usage
        && !SendingRef.SameUsageMove.FloatChecked(sending)
        && CarrierTypes.Of(target.Item.Carrier) is PrimitiveType { Kind: Primitive.Single or Primitive.Double } carrier
            ? (field.Place, carrier)
            : null;

    /// <summary>The carrier of a floating-point receiver held in its native carrier (<c>float</c> or <c>double</c>), which <c>ElementaryMoveConverter.Convert</c>'s floating-point
    /// arm stores into from a fixed-point sender (<see cref="FloatOf"/>); null for any other receiver, and for one stored as its image (its IEEE window bytes,
    /// <c>NumericRenderer.ImageOfCarrier</c>).</summary>
    private static PrimitiveType? FloatReceiverCarrier(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, Pic.IsFloat: true }
        && CarrierTypes.Of(target.Item.Carrier) is PrimitiveType { Kind: Primitive.Single or Primitive.Double } carrier
            ? carrier
            : null;

    /// <summary>A FIXED-POINT value stored into a floating-point receiver (§2023:14.9.25.4 GR6d: the sending operand's algebraic value transferred into the receiving
    /// item as §2023:14.6.8 defines; and §2023:14.9.25.4 GR6d.4 for a receiver "described with a standard floating-point usage"), <c>ElementaryMoveConverter.Convert</c>'s floating-point arm for a
    /// fixed-point sender, as nodes. A binary64 receiver takes the value through
    /// <c>NumericRenderer.Real</c>'s scaled arm: an integer (scale 0) carrier converted by C#'s numeric conversion of a <c>long</c> or <c>ulong</c>, or by
    /// <c>Int128</c>'s or an unsigned 16-byte item's <c>UInt128</c>'s explicit operator to <c>double</c>, and otherwise
    /// <c>CobolFloat.ScaledToDouble(unscaled, scale)</c>, the correctly rounded conversion. A binary32 receiver takes it in one rounding,
    /// <c>CobolFloat.ScaledToSingle</c>, never a binary64 narrowed (an unsigned 16-byte item's value by the <c>ScaledMagnitude</c> twin of each), checked by <c>CobolFloat.StoreScaledSingleChecked</c>, whose infinite result is
    /// GR6d.4.a's EC-DATA-OVERFLOW. No fixed-point value exceeds binary64, so the binary64 store is unchecked. Null for a literal past
    /// 18 digits, which <c>ElementaryMoveConverter.Convert</c> renders on the wide lane (<c>NumericRenderer.LiteralNum</c>).</summary>
    private static EmitExpr? FloatOf(EmitBuilder b, NumValue value, BoundOperand sender, PrimitiveType carrier)
    {
        if (LiteralText(sender) is not null && value.Unscaled.Type is not PrimitiveType { Kind: Primitive.Int64 }) return null;
        if (carrier.Kind == Primitive.Single)
            return Scaled(RuntimeRefs.CobolFloat.ScaledToSingle, RuntimeRefs.CobolFloat.ScaledMagnitudeToSingle) is { } single
                ? b.Call(RuntimeRefs.CobolFloat.StoreScaledSingleChecked, null, single)
                : null;
        EmitExpr? real = value.Scale == 0
            ? value.Unscaled.Type switch
            {
                PrimitiveType { Kind: Primitive.Int64 or Primitive.UInt64 } => b.Convert(value.Unscaled, carrier, ConversionKind.NumericWiden),
                PrimitiveType { Kind: Primitive.Int128 } => b.Convert(value.Unscaled, carrier, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Double),
                PrimitiveType { Kind: Primitive.UInt128 } => b.Convert(value.Unscaled, carrier, ConversionKind.UserDefined, false, RuntimeRefs.UInt128.op_Explicit_UInt128),
                _ => null,
            }
            : Scaled(RuntimeRefs.CobolFloat.ScaledToDouble, RuntimeRefs.CobolFloat.ScaledMagnitudeToDouble);
        // C# keeps an explicit cast of a binary64 value, `(double)(…)`, as a precision narrowing (conv.r8), so the tree states an explicit identity conversion to
        // the receiver's type.
        return real is null ? null : b.Convert(real, carrier, ConversionKind.Identity);

        // The value at its scale: an unsigned 16-byte item's content by the magnitude's conversion, since no Int128 holds all of it.
        EmitExpr? Scaled(MethodRef signed, MethodRef magnitude) =>
            NumValue.IsUnsignedWide(value.Unscaled) ? b.Call(magnitude, null, value.Unscaled, b.Constant(Int, value.Scale))
            : NumValue.Widened(b, value.Unscaled) is { } wide ? b.Call(signed, null, wide, b.Constant(Int, value.Scale)) : null;
    }

    /// <summary>A numeric-edited receiver held in its own string field (the three edited forms: the fixed-point mask's <c>CobolEdit.Format</c>, the
    /// floating-point mask's <c>FloatEdit.FormatFloatStore</c> and the LOCALE picture's <c>CobolLocaleEdit.Format</c>), PICTURE EDITING rules included.</summary>
    private static bool IsEditedReceiver(Place target) =>
        target is MemberPlace or DynTablePlace or RedefViewPlace { Coding: null }
        && target.Item is { IsGroup: false, StoreAsImage: false, IsDynamicLength: false, IsAnyLength: false, Pic: { Category: PicCategory.NumericEdited } pic }
        && (pic.EditMask is not null || pic.LocaleEdit is not null);

    /// <summary>A fill that sends no number into a numeric-edited receiver: a figurative constant other than ZERO, or an <c>ALL literal</c>, whose characters are no
    /// number (<c>ElementaryMoveConverter.FillNumber</c> is null) fills the receiver's every character position with the string §2023:8.3.3.6.4 GR2 repeats to its size,
    /// unedited, as <c>ElementaryMoveConverter.Convert</c>'s whole-width fill does: <c>new string(fill, length)</c> of the figurative's character in the receiver's
    /// context (§2023:14.9.25.4 GR7; <see cref="MoveClassifier.FillFor(BoundFigurative, DataItem)"/>), or the literal repeated to the length. Null for every other sender.</summary>
    private static EmitExpr? EditedFill(EmitContext ctx, EmitBuilder b, BoundOperand sender, DataItem target)
    {
        if (ElementaryMoveConverter.FillNumber(ctx, sender, target) is not null) return null;
        int length = target.Pic!.Length;
        return sender switch
        {
            BoundFigurative { Kind: not 'Z' } f => b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, target)), b.Constant(Int, length)),
            BoundAllLiteral all => LongText.Repeated(b, all.Literal, length),
            _ => null,
        };
    }

    /// <summary>The edited image a numeric-edited receiver takes (§2023:14.9.25.4 GR6, "along with any editing specified for … the receiving data item"), by the receiver's
    /// form, the one dispatch over them. A floating-point edited receiver (§2023:14.6.8.4) takes the sender's exact form whole
    /// (<see cref="FloatEdited"/>); a fixed-point mask or a LOCALE picture takes the sender's value at the scale <see cref="Edited"/> describes: a fixed-point value at
    /// its own scale, a floating-point, standard decimal or unsigned 16-byte value landed at the receiver's (§2023:14.6.8.2 GR4). Null, which leaves the MOVE to the
    /// caller's other stores, for a sender of no class below (a computed value, the arithmetic family's) and a place with no tree.</summary>
    private static EmitExpr? EditedImage(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (target.Pic!.IsFloatEdited)
            return EditedSender(ctx, b, places, sender, target) is { } value ? FloatEdited(ctx, b, FloatEditedEntry.Of(b, value), target)
                : FloatSent(b, places, sender, target) is { } real ? FloatEdited(ctx, b, FloatEditedEntry.Of(b, real), target)
                : DecimalSent(ctx, b, places, sender) is { } exact ? FloatEdited(ctx, b, new FloatEditedEntry(RuntimeRefs.FloatEdit.FormatFloatStore_CobolDec_FloatMask_CobolRounding, [exact]), target)
                : null;
        return (EditedSender(ctx, b, places, sender, target) ?? Landed(b, places, sender, target) ?? DecimalLanded(ctx, b, places, sender, target)) is { } landed
            ? Edited(ctx, b, landed, target)
            : null;
    }

    /// <summary>The fixed-point value an edited receiver edits: <see cref="FixedPointSender"/>'s, a fill that sends a number (<c>ElementaryMoveConverter.AllLiteralNumber</c>'s
    /// digits, §2023:14.9.25.4 GR6d.3.b), or an alphanumeric or national literal or item read as an unsigned integer (§2023:14.9.25.4 GR5: the
    /// characters of an elementary alphanumeric sender "are treated as an unsigned integer" and edited; <c>ElementaryMoveConverter.CharacterStore</c>'s numeric-edited arm,
    /// <c>NumericText.FromAlphanumericSending</c> at scale 0). Null for every other sender.</summary>
    private static NumValue? EditedSender(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target) =>
        FixedPointSender(ctx, b, places, sender, target)
        ?? (ElementaryMoveConverter.FillNumber(ctx, sender, target) is not null
            || sender is BoundStringLiteral { Category: PicCategory.Alphanumeric or PicCategory.National }
                or BoundFieldOperand { Place: MemberPlace or DynTablePlace, Place.Item: { IsGroup: false, StoreAsImage: false, Pic.Category: PicCategory.Alphanumeric or PicCategory.National } }
                ? Sent(ctx, b, places, sender, target)
                : null);

    /// <summary>The overload of <c>FloatEdit.FormatFloatStore</c> a sender's carrier takes and its leading value arguments, as nodes: a
    /// fixed-point value its unscaled <c>Int128</c> and scale (an unsigned 16-byte one its <c>UInt128</c> through <c>FormatFloatStoreU</c>), a binary64 value itself.</summary>
    private readonly record struct FloatEditedEntry(MethodRef Store, EmitExpr[] Leading)
    {
        public static FloatEditedEntry Of(EmitBuilder b, NumValue value) =>
            NumValue.IsUnsignedWide(value.Unscaled)
                ? new(RuntimeRefs.FloatEdit.FormatFloatStoreU, [value.Unscaled, b.Constant(Int, value.Scale)])
                : new(RuntimeRefs.FloatEdit.FormatFloatStore_Int128_Int32_FloatMask_CobolRounding,
                    [NumValue.Widened(b, value.Unscaled) ?? value.Unscaled, b.Constant(Int, value.Scale)]);

        public static FloatEditedEntry Of(EmitBuilder b, EmitExpr real) =>
            new(RuntimeRefs.FloatEdit.FormatFloatStore_Double_FloatMask_CobolRounding, [real]);
    }

    /// <summary>The floating-point edit of a MOVE (§2023:14.6.8.4: the receiver takes the sender's value as a floating-point numeric-edited item, its significand's
    /// dropped digits truncated, GR2): <c>FloatEdit.FormatFloatStore</c> of the sender's exact form (<see cref="FloatEditedEntry"/>) with the receiver's mask, which holds its
    /// editing configuration (<see cref="EditMaskTable"/>), and TRUNCATION.</summary>
    private static EmitExpr FloatEdited(EmitContext ctx, EmitBuilder b, FloatEditedEntry entry, DataItem target) =>
        b.Call(entry.Store, null, [.. entry.Leading, ctx.Masks.Of(b, target), RoundingMode(b, CobolRounding.Truncation)]);

    /// <summary>The sending value a mask-edited receiver edits (§2023:14.9.25.4 GR6) and a floating-point receiver converts (GR6d.4), the scaled value
    /// <c>NumericRenderer.AsNum</c> gives <c>ElementaryMoveConverter.Convert</c>'s numeric-edited and floating-point arms: <see cref="Sent"/>'s value of a fixed-point numeric literal
    /// (<see cref="LiteralText"/>), the figurative constant ZERO, a fixed-point numeric item held in its native carrier or stored as its image, or a numeric-edited item de-edited (<see cref="DeEdited"/>). Null for every other
    /// sender: a fill that sends a number (a floating-point receiver does not read it here as <c>ElementaryMoveConverter.AllLiteralNumber</c>'s digits; an edited receiver
    /// asks <see cref="EditedSender"/>), an alphanumeric sender (a character move or <c>AlnumNum</c>), a
    /// computed or floating-point value (<see cref="Landed"/> and <see cref="FloatSent"/> take a floating-point item), and a place with no tree.</summary>
    private static NumValue? FixedPointSender(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target) =>
        (LiteralText(sender) is not null || sender is BoundFigurative { Kind: 'Z' }
            or BoundFieldOperand { Place: MemberPlace or DynTablePlace, Place.Item.Pic.Category: PicCategory.Numeric or PicCategory.NumericEdited })
        && ElementaryMoveConverter.FillNumber(ctx, sender, target) is null
            ? Sent(ctx, b, places, sender, target)
            : null;

    /// <summary>The FIXED-POINT mask edit of a MOVE (§2023:14.9.25.4 GR6, "along with any editing specified for, or de-editing implied by, the receiving data item"):
    /// <c>CobolEdit.Format</c> of the sender's unscaled value at its own scale, whose "further alignment, zero fill or truncation, and transfer of digits take place as described
    /// in … 13.18.40" (§2023:14.6.8.2 GR5), with the receiver's mask, which holds its editing
    /// configuration (<see cref="EditMaskTable"/>).
    /// A LOCALE picture (§2023:13.18.40.5 GR9 on) edits through <c>CobolLocaleEdit.Format(unscaled, scale, picture, locale, size, blankWhenZero)</c>: its locale is the
    /// one current when it edits (GR11), named by its tag or null for the current locale, and it takes no currency string and no
    /// DECIMAL-POINT IS COMMA (GR9; §2023:12.3.7.4 GR14).</summary>
    internal static EmitExpr Edited(EmitContext ctx, EmitBuilder b, NumValue value, DataItem target)
    {
        var pic = target.Pic!;
        if (NumValue.IsUnsignedWide(value.Unscaled)) value = UnsignedWideLanded(b, value, pic.ReceiverScale());
        var unscaled = NumValue.Widened(b, value.Unscaled) ?? value.Unscaled;
        if (pic.LocaleEdit is { } locale)
            return b.Call(LocaleFormat, null, unscaled, b.Constant(Int, value.Scale), b.Constant(Text, locale.Picture), b.Constant(Text, locale.Locale.Tag),
                b.Constant(Int, locale.Size), b.Constant(Bool, target.BlankWhenZero));
        return b.Call(RuntimeRefs.CobolEdit.Format, null, unscaled, b.Constant(Int, value.Scale), ctx.Masks.Of(b, target));
    }

    private static readonly MethodRef LocaleFormat = RuntimeRefs.CobolLocaleEdit.Format;

    /// <summary>The capacity-checked edit of a FIXED-POINT value (§2023:14.7.5 case 3: false when the aligned value's significant digits exceed the mask), the twin of
    /// <see cref="Edited"/> for a store that raises or latches the size error condition, into <paramref name="image"/>, an <c>out</c> argument: a format-2 LOCALE picture's
    /// <c>CobolLocaleEdit.TryFormat</c>, else the mask's <c>CobolEdit.TryFormat</c>. The arithmetic statement's checked store (<c>NumericStoreEmitter</c>) and the report's
    /// raising implicit COMPUTE (<c>ElementaryMoveConverter.Convert</c>) share it.</summary>
    internal static EmitExpr TryEdited(EmitContext ctx, EmitBuilder b, NumValue value, DataItem target, EmitExpr image)
    {
        var pic = target.OperandPic!;
        var landed = NumValue.Widened(b, value.Unscaled) ?? value.Unscaled;
        if (pic.LocaleEdit is { } le)
            return b.Call(RuntimeRefs.CobolLocaleEdit.TryFormat, null, landed, b.Constant(Int, value.Scale), b.Constant(Text, le.Picture), b.Constant(Text, le.Locale.Tag),
                b.Constant(Int, le.Size), image, b.Constant(Bool, target.BlankWhenZero));
        return b.Call(RuntimeRefs.CobolEdit.TryFormat, null, landed, b.Constant(Int, value.Scale), ctx.Masks.Of(b, target), image);
    }

    /// <summary>The edit of a FIXED-POINT value under ROUNDED mode is PROHIBITED with checking off: the image of a value the picture holds whole, and for any other the
    /// raise of §2023:14.7.4.3 GR7, <c>(TryFormat(…, out var image, …) ? image : throw CobolSizeError.ProhibitedInexact())</c>, which the caller's keep takes. The plain
    /// <see cref="Edited"/> drops the high-order digits a MOVE drops, and rule 7 stores no part of a value it refuses.</summary>
    internal static EmitExpr EditedOrProhibited(EmitContext ctx, EmitBuilder b, NumValue value, DataItem target) =>
        ImageOrThrow(b, ctx.Names, image => TryEdited(ctx, b, value, target, image), b.Call(RuntimeRefs.CobolSizeError.ProhibitedInexact, null));

    /// <summary>A Try format's image as an expression: <paramref name="tryFormat"/> into a fresh image local, whose false answer throws <paramref name="error"/>.</summary>
    internal static EmitExpr ImageOrThrow(EmitBuilder b, NameAllocator names, Func<EmitExpr, EmitExpr> tryFormat, EmitExpr error)
    {
        var image = b.NewLocal(names.Next(NameStems.StoredValue), Text);
        return b.Conditional(tryFormat(b.OutDeclaration(image)), b.Load(b.LocalAt(image)), b.ThrowExpr(error, Text));
    }

    /// <summary>The edit of a value into a floating-point numeric-edited receiver: <c>FloatEdit.FormatFloatStore</c> over the value's exact form
    /// (<see cref="FloatEditEntry"/>), its significand's dropped digits rounded by <paramref name="mode"/>: truncation for a MOVE (§2023:14.6.8.4 GR2), the receiver's
    /// §2023:14.7.4.3 mode for an arithmetic store and the report's rounded implicit COMPUTE, where an inexact PROHIBITED raises <c>CobolSizeError.ProhibitedInexact</c>
    /// (rule 7) for the caller's keep to catch.</summary>
    internal static EmitExpr EditedFloat(EmitContext ctx, EmitBuilder b, NumX value, DataItem target, CobolRounding mode)
    {
        var (store, _, leading) = FloatEditEntry(b, value);
        return b.Call(store, null, [.. leading, ctx.Masks.Of(b, target), RoundingMode(b, mode)]);
    }

    /// <summary>The capacity-checked twin of <see cref="EditedFloat"/> (<c>FloatEdit.TryFormatFloat</c>, §2023:14.7.5 cases 3 and 4 and §2023:14.7.4.3 GR7's
    /// PROHIBITED-inexact), into <paramref name="image"/>, an <c>out</c> argument. <paramref name="underflowIsSizeError"/> is <see cref="FloatUnderflow"/>'s answer for the
    /// statement.</summary>
    internal static EmitExpr TryEditedFloat(EmitContext ctx, EmitBuilder b, NumX value, DataItem target, CobolRounding mode, bool underflowIsSizeError, EmitExpr image)
    {
        var (_, tryStore, leading) = FloatEditEntry(b, value);
        return b.Call(tryStore, null, [.. leading, ctx.Masks.Of(b, target), image, RoundingMode(b, mode), b.Constant(Bool, underflowIsSizeError)]);
    }

    /// <summary>§2014:14.7.3.2 GR11a before the store of an arithmetic result into a floating-point numeric-edited resultant: under standard-decimal arithmetic a value
    /// the ROUNDED phrase takes past the SDIDI's largest raises EC-SIZE-OVERFLOW (<c>FloatEdit.RoundWithinSdidi</c>), so the resultant is unchanged. Only an item whose
    /// exponent has four digits could hold it, a TRUNCATION never leaves the range, and the rule is COBOL-2014's
    /// (<see cref="DialectBehavior.RoundedResultMayExceedSdidi"/>), so every other store reads the value as it is.</summary>
    internal static NumX RoundedWithinIntermediate(EmitContext ctx, NumX value, PicInfo pic, CobolRounding mode)
    {
        if (value.Carrier is not SdidiCarrier || mode is CobolRounding.Truncation or CobolRounding.Prohibited
            || ctx.CurrentOptions.Arithmetic != ArithmeticMode.StandardDecimal
            || DialectBehaviors.IsActive(DialectBehavior.RoundedResultMayExceedSdidi, ctx.Data.DialectLevel)
            || new FloatEdit.FloatMask(pic.EditMask!, commaMode: pic.DecimalPointIsComma).ExpDigits < 4)
            return value;
        var b = ctx.NodeBuilder;
        return value with { Node = b.Call(RuntimeRefs.FloatEdit.RoundWithinSdidi, null, value.Node, ctx.Masks.Of(b, pic, blankWhenZero: false), RoundingMode(b, mode)) };
    }

    private static EmitExpr RoundingMode(EmitBuilder b, CobolRounding mode) => b.Constant(RuntimeRefs.Types.CobolRounding, (int)mode);

    /// <summary>The floating-point numeric-edited form's entry (unchecked and checked members and the leading value arguments) for a value's carrier: one choice for the
    /// two forms, total over <see cref="NumCarrier"/>, with the exact value a floating-point resultant takes whole (<see cref="NumericRenderer.ExactWhole"/>). The unsigned-wide carrier takes its own distinctly named entries (so a <c>UInt128</c> is never handed to the
    /// <c>Int128</c> overload). An engine-produced approximation (a function's returned value, a non-integer power) is its shortest round-trip decimal - 0.3 is
    /// +3.0000000000000000E-01, not the binary expansion's +2.9999999999999998E-01 - exactly as beside an operator (<c>CobolDec.FromNativeApproximation</c>); only a
    /// floating-point data item is read by its exact binary value.</summary>
    private static (MethodRef Store, MethodRef Try, EmitExpr[] Leading) FloatEditEntry(EmitBuilder b, NumX value) => value.Carrier switch
    {
        ExactCarrier => (RuntimeRefs.FloatEdit.FormatFloatStoreExact, RuntimeRefs.FloatEdit.TryFormatFloatExact, [value.Node]),
        Binary64Carrier { Approximate: true } => (RuntimeRefs.FloatEdit.FormatFloatStore_CobolDec_FloatMask_CobolRounding,
            RuntimeRefs.FloatEdit.TryFormatFloat_CobolDec_FloatMask_RefString_CobolRounding_Boolean, [b.Call(RuntimeRefs.CobolDec.FromNativeApproximation, null, value.Node)]),
        Binary64Carrier => (RuntimeRefs.FloatEdit.FormatFloatStore_Double_FloatMask_CobolRounding,
            RuntimeRefs.FloatEdit.TryFormatFloat_Double_FloatMask_RefString_CobolRounding_Boolean, [value.Node]),
        SdidiCarrier => (RuntimeRefs.FloatEdit.FormatFloatStore_CobolDec_FloatMask_CobolRounding,
            RuntimeRefs.FloatEdit.TryFormatFloat_CobolDec_FloatMask_RefString_CobolRounding_Boolean, [value.Node]),
        UnsignedWideCarrier => (RuntimeRefs.FloatEdit.FormatFloatStoreU, RuntimeRefs.FloatEdit.TryFormatFloatU, [value.Node, b.Constant(Int, value.Scale)]),
        ScaledCarrier => (RuntimeRefs.FloatEdit.FormatFloatStore_Int128_Int32_FloatMask_CobolRounding,
            RuntimeRefs.FloatEdit.TryFormatFloat_Int128_Int32_FloatMask_RefString_CobolRounding_Boolean,
            [NumValue.Widened(b, value.Node) ?? throw new InvalidOperationException("a floating-point edited resultant of a value no Int128 holds"), b.Constant(Int, value.Scale)]),
        WideCarrier => throw value.Carrier.Unsettled(),
    };

    /// <summary>An unsigned 16-byte sender's <c>UInt128</c> landed at an edited receiver's scale, <c>NumericRenderer.EditedLandingNode</c>'s unsigned-wide arm of a MOVE as nodes:
    /// <c>CobolNum.RescaleStoreCapU(value, scale, receiverScale, Truncation)</c> at every scale, its own included, because the edit takes an <c>Int128</c>; truncation is the
    /// MOVE's alignment (§2023:14.6.8.2 GR4).</summary>
    private static NumValue UnsignedWideLanded(EmitBuilder b, NumValue value, int receiverScale) =>
        new(b.Call(RuntimeRefs.CobolNum.RescaleStoreCapU, null, value.Unscaled, b.Constant(Int, value.Scale), b.Constant(Int, receiverScale),
            b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation)), receiverScale);

    /// <summary>The carrier a fixed-point receiver's store narrows to, and whether the receiver holds that value as its character image (<paramref name="holdsImage"/>, a leaf of a
    /// group the program uses as a whole, <see cref="ImageReceiverCarrier"/>) or in the carrier itself (<see cref="NativeCarrier"/>); null for a float and every
    /// receiver neither rule accepts. The other stores of a landed numeric value ask it: ACCEPT (<see cref="AcceptNodes"/>) and a computed MOVE
    /// (<see cref="ComputedNumericMove"/>).</summary>
    internal static PrimitiveType? StoreCarrier(Place target, out bool holdsImage)
    {
        holdsImage = ImageReceiverCarrier(target) is not null;
        return ReceiverCarrier(target) ?? ImageReceiverCarrier(target);
    }

    /// <summary>The carrier of a receiver of the class, or null (<see cref="NativeCarrier"/>).</summary>
    private static PrimitiveType? ReceiverCarrier(Place target) => target is MemberPlace or DynTablePlace ? NativeCarrier(target.Item) : null;

    /// <summary>The one membership rule of the class, for the receiver and the sender alike: the carrier of an elementary numeric item of a fixed-point picture
    /// whose value is its native carrier, or null. The carrier is <see cref="NumValue.NarrowedCarrier"/>'s (<c>long</c>, <c>Int128</c>, <c>ulong</c>, or <c>UInt128</c>
    /// for an unsigned 16-byte binary item, whose container's bits cross from the store's <c>Int128</c> as <see cref="Stored"/> says), the rule the store narrows by,
    /// and it must be the binder's (<see cref="CarrierTypes"/>). A floating-point item, an item stored as its character image (<see cref="ImageReceiverCarrier"/>'s) and a LOCALE-edited item are not. <see cref="SetNodes"/> asks it of a SET statement's numeric receiver.</summary>
    internal static PrimitiveType? NativeCarrier(DataItem item)
    {
        if (item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, LocaleEdit: null } pic }) return null;
        return NumValue.NarrowedCarrier(pic) is { } carrier && CarrierTypes.Of(item.Carrier) is PrimitiveType { Kind: var kind } && kind == carrier.Kind ? carrier : null;
    }

    /// <summary>The sending value, <c>NumericRenderer.AsNum</c>'s scaled value (or <c>ElementaryMoveConverter.FillNumber</c>'s, which is asked first) as nodes; null for a sender of
    /// no other class or a place with no tree.</summary>
    private static NumValue? Sent(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (ElementaryMoveConverter.FillNumber(ctx, sender, target) is var (digits, scale))
            return new NumValue(digits.Length <= NumValue.LongDigits ? b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture))
                : b.Call(DigitMagnitude, null, b.Constant(Text, digits)), scale);
        if (LiteralText(sender) is { } literal) return Literal(b, literal);
        switch (sender)
        {
            case BoundFigurative { Kind: 'Z' }:   // ZERO in a numeric context is the value zero (NumericRenderer's figurative arm)
                return new NumValue(b.Constant(Long, 0L), 0);
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field when NativeCarrier(field.Place.Item) is not null:
                return places.TryRead(field.Place, out var read) ? new NumValue(read, field.Place.Item.Pic!.Scale) : null;
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace, Place.Item.StoreAsImage: true } field:
                return NumValue.OfImage(b, places, field.Place, SendingRef.MoveToNumeric);
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
                when field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.NumericEdited, IsFloatEdited: false } }:
                return DeEdited(ctx, b, places, field.Place);
            case BoundStringLiteral { Category: PicCategory.Alphanumeric or PicCategory.National } text:
                return AsUnsignedInteger(b, b.Constant(Text, text.Value));
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
                when field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic.Category: PicCategory.Alphanumeric or PicCategory.National }:
                return places.TryRead(field.Place, out var characters) && characters.Type is PrimitiveType { Kind: Primitive.String }
                    ? AsUnsignedInteger(b, characters)
                    : null;
            default:
                return null;
        }
    }

    /// <summary>The de-editing of a numeric-edited sender (§2023:14.9.25.4 GR6d.1: "If the category of the sending operand is numeric-edited, the content of the sending
    /// operand shall be as specified in 14.6.13.2, Incompatible data, and de-editing establishes the operand's numeric value, which may be signed"; the runtime holds the
    /// §2023:14.6.13.2 GR4 test), <c>NumericRenderer.FieldNum</c>'s de-editing arms as nodes:
    /// a mask-edited item through <c>CobolEdit.DeEdit</c> with its BLANK WHEN ZERO, DECIMAL-POINT IS COMMA, PICTURE EDITING rules and currency string (the typed facts
    /// <see cref="Edited"/> writes), at the mask's scale; a LOCALE-edited one through <c>CobolLocaleEdit.DeEdit</c> under its locale, at its picture's scale; both
    /// <see cref="PicInfo.ReceiverScale"/>. Null for a read that is no string.</summary>
    private static NumValue? DeEdited(EmitContext ctx, EmitBuilder b, PlaceTree places, Place place)
    {
        var item = place.Item;
        var pic = item.Pic!;
        if (!places.TryRead(place, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }) return null;
        // the one de-editing rule, NumValue.DeEdited (the arithmetic operand takes it too)
        return pic.LocaleEdit is null && pic.EditMask is null ? null : new NumValue(NumValue.DeEdited(ctx, b, image, item), pic.ReceiverScale());
    }

    /// <summary>A floating-point sender of another usage than the receiver's (§2023:14.9.25.4 GR6d.2, a numeric sending operand; GR6c does not apply): its binary64
    /// value read as a MOVE's numeric sending operand (<see cref="FloatRead"/> under <see cref="SendingRef.MoveToNumeric"/>). Null for any other sender, for an item stored as
    /// its image (the windowed decode), and for a sender of the receiver's own floating-point usage, which is GR6c's copy (<see cref="SameUsageFloat"/>) or <c>ElementaryMoveConverter.Convert</c>'s.</summary>
    private static EmitExpr? FloatSent(EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target) =>
        sender is BoundFieldOperand field
        && !(target.Pic is { IsFloat: true } receiving && field.Place.Item.Pic is { IsFloat: true } sending && receiving.Usage == sending.Usage)
            ? FloatRead(b, places, field.Place, SendingRef.MoveToNumeric)
            : null;

    /// <summary>The one BINARY64 READ of a floating-point item held in its native carrier, as nodes: <c>NumericRenderer.ReadOf</c>'s floating-point arm, the item's
    /// <c>float</c> or <c>double</c> read explicitly as <c>double</c>, checked by <c>CobolFloat.Sending</c> where <paramref name="sending"/>'s context checks a standard
    /// floating-point usage (§2023:14.6.13.2 GR3, <see cref="SendingRefRules.FloatChecked"/>). The MOVE's floating-point sender reads it here. Null for any other place, and for an item stored as its image.</summary>
    private static EmitExpr? FloatRead(EmitBuilder b, PlaceTree places, Place place, SendingRef sending)
    {
        if (place is not (MemberPlace or DynTablePlace)
            || place.Item is not { IsGroup: false, StoreAsImage: false, Pic: { IsFloat: true } pic } item
            || !places.TryRead(place, out var read) || read.Type is not PrimitiveType { Kind: Primitive.Single or Primitive.Double } carrier) return null;
        var real = b.Convert(read, Double, carrier.Kind == Primitive.Double ? ConversionKind.Identity : ConversionKind.NumericWiden);
        return sending.FloatChecked(pic) ? b.Call(RuntimeRefs.CobolFloat.Sending_Double, null, real) : real;
    }

    /// <summary>A floating-point sender's value stored into a floating-point receiver of another usage, <c>ElementaryMoveConverter.Convert</c>'s floating-point arm for a binary64
    /// value: a binary64 receiver takes it through an explicit identity cast; a binary32 one through <c>CobolFloat.StoreSingleChecked</c>, whose infinite result from a
    /// finite value is §2023:14.9.25.4 GR6d.4.a's EC-DATA-OVERFLOW.</summary>
    private static EmitExpr FloatStored(EmitBuilder b, EmitExpr real, PrimitiveType carrier) =>
        carrier.Kind == Primitive.Single ? b.Call(RuntimeRefs.CobolFloat.StoreSingleChecked, null, real) : b.Convert(real, carrier, ConversionKind.Identity);

    /// <summary>The kind of the binary64 a floating-point item sends (<see cref="FloatSent"/>).</summary>
    private static FloatKind SentKind(BoundOperand sender) => NumericRenderer.FloatItemCarrier(((BoundFieldOperand)sender).Place.Item.Pic!).Kind;

    /// <summary>A floating-point sender landed at a fixed-point numeric-EDITED receiver's scale (§2023:14.6.8.2 GR4: the value "is transferred to the receiving digits with
    /// zero fill or truncation on either end as required"): <c>CobolFloat.ToScaledUnchecked</c> at the receiver's <see cref="PicInfo.ReceiverScale"/> with truncation,
    /// the low-order digits past the carrier kept as a MOVE keeps them, so the edit that follows aligns nothing. <c>NumericRenderer.EditedLandingNode</c>'s floating-point arm of an unchecked MOVE, as nodes; null for any sender
    /// <see cref="FloatSent"/> refuses.</summary>
    private static NumValue? Landed(EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (FloatSent(b, places, sender, target) is not { } real) return null;
        int scale = target.Pic!.ReceiverScale();
        return new NumValue(new NumNodes(b).FloatToScaled(real, SentKind(sender), scale, CobolRounding.Truncation, checkedLanding: false), scale);
    }

    /// <summary>An alphanumeric or national sender's characters "treated as if it were an unsigned integer of category numeric" over its rightmost 31 positions, checked for
    /// a MOVE's sending operand (§2023:14.9.25.4 GR6d.3, GR6d.1's EC-DATA-INCOMPATIBLE): <c>NumericText.FromAlphanumericSending</c> at scale 0, <c>NumericRenderer.AlnumNum</c>'s
    /// value under <c>SendingRef.MoveToNumeric</c>, as nodes.</summary>
    private static NumValue AsUnsignedInteger(EmitBuilder b, EmitExpr characters) =>
        new(b.Call(FromAlphanumericSending, null, characters), 0);

    /// <summary>The text of a sender that is a numeric literal: one the source wrote, or a value the binder computed and holds as a literal, an operand wrapping a
    /// <see cref="BoundNumLiteral"/> with no floating-point carrier (the extreme a SET CONTENT stores, §2023:14.9.39.4 GR32 and GR36, which <c>SetContentBinder</c> binds as
    /// the MOVE's sender). <c>NumericRenderer</c> renders both through its one literal rendering, <c>LiteralNum</c>; a literal that denotes a binary float carrier's value
    /// (<see cref="BoundNumLiteral.Carrier"/>) is that value on the binary64 lane and is not one. Null for every other sender.</summary>
    private static string? LiteralText(BoundOperand sender) => sender switch
    {
        BoundNumericLiteral { Carrier: null } literal => literal.Text,
        BoundComputedOperand { Expr: BoundNumLiteral { Carrier: null } computed } => computed.Text,
        _ => null,
    };

    /// <summary>A numeric literal's unscaled value and scale, <c>EmitText.UnscaledLit</c>'s pair, carried as <c>EmitText.IntLiteralCore</c> decides: a <c>long</c>
    /// constant, or <c>Int128.Parse</c> of its digits past 18, for a literal of either notation: a floating-point literal's exact value (§2023:8.3.3.3.3 GR5) is the same pair, and a MOVE
    /// transfers it with no rounding (§2023:14.6.8.2 GR4). Null for a floating-point literal whose exponent places it past the lane
    /// (<see cref="NumericLanes.LiteralLeavesScaledLane"/>) and for a magnitude past <c>Int128</c> (the unsigned-wide lane, which only a compiler-synthesized literal reaches): each takes
    /// <c>ElementaryMoveConverter.Convert</c>'s store, over <c>NumericRenderer.LiteralNum</c>'s exact value.</summary>
    private static NumValue? Literal(EmitBuilder b, string text)
    {
        if (!NumericLiteral.TryUnscaledParts(text, out string digits, out int scale) || NumericLanes.LiteralLeavesScaledLane(text, scale)) return null;
        return IntegerConstant(b, digits) is { } unscaled ? new NumValue(unscaled, scale) : null;
    }

    /// <summary>A signed integer's digits as the one integer-literal builder carries them (<see cref="NumNodes.IntLiteral"/>: a <c>long</c> constant up to 18 digits,
    /// <c>Int128.Parse</c> of its digits past them); null for a magnitude past <c>Int128</c>, the unsigned-wide lane, which this class's native stores do not take: such a
    /// sender takes <c>ElementaryMoveConverter.Convert</c>'s store, which renders the same literal through the same builder.</summary>
    private static EmitExpr? IntegerConstant(EmitBuilder b, string signedDigits)
    {
        var literal = new NumNodes(b).IntLiteral(signedDigits, out bool unsigned);
        return unsigned ? null : literal;
    }

    /// <summary>A sender whose value is a standard decimal item (<c>CobolDec</c>), as nodes: a floating-point edited item held in its own string
    /// is the exact value de-editing establishes (§2023:14.9.25.4 GR6d.1), <c>FloatEdit.DeEditFloat</c> with its
    /// mask (<see cref="EditMaskTable"/>), <c>NumericRenderer.FieldNum</c>'s floating-point edited arm. Null for every other sender and for a read that is
    /// no string.</summary>
    private static EmitExpr? DecimalSent(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender)
    {
        if (sender is not BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
            || field.Place.Item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.NumericEdited, IsFloatEdited: true, EditMask: not null } } item
            || !places.TryRead(field.Place, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }) return null;
        return NumValue.DeEditedFloat(ctx, b, image, item);
    }

    /// <summary>A standard decimal value stored into a native fixed-point receiver, <c>NumericRenderer.StoreNode</c>'s SDIDI arm of a MOVE as nodes: <c>FixedPointStore.Store(value,
    /// profile, Truncation)</c>, the value aligned at the receiver's scale with truncation (§2023:14.6.8.2 GR4), narrowed as <see cref="Stored"/> narrows.</summary>
    private static EmitExpr DecimalStored(EmitBuilder b, EmitExpr value, EmitExpr profile, PrimitiveType carrier) =>
        NumValue.Narrowed(b, b.Call(StoreDecimal, null, value, profile, b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation)), carrier);

    /// <summary>A standard decimal value landed at a mask-edited receiver's scale, <c>NumericRenderer.EditedLandingNode</c>'s unchecked SDIDI arm of a MOVE as nodes:
    /// <c>value.ToUnscaled(receiverScale, Truncation)</c> (§2023:14.6.8.2 GR4), which the edit takes at that scale; null for any sender <see cref="DecimalSent"/>
    /// refuses.</summary>
    private static NumValue? DecimalLanded(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (DecimalSent(ctx, b, places, sender) is not { } value) return null;
        int scale = target.Pic!.ReceiverScale();
        return new NumValue(b.Call(RuntimeRefs.CobolDec.ToUnscaled, value, b.Constant(Int, scale),
            b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation)), scale);
    }

    /// <summary>A standard decimal value stored into a floating-point receiver, handed over whole so the test is on the algebraic value (§2023:14.9.25.4 GR6d.4.a,
    /// EC-DATA-OVERFLOW for a value farther from zero than the receiver's usage permits): <c>CobolFloat.StoreChecked(value, single)</c>, cast to the receiver's carrier
    /// (an identity conversion for binary64; for binary32 the narrowing of a value the call already rounded to binary32).
    /// <c>ElementaryMoveConverter.Convert</c>'s floating-point arm for a decimal sender, as nodes.</summary>
    private static EmitExpr DecimalStoredAsFloat(EmitBuilder b, EmitExpr value, PrimitiveType carrier)
    {
        bool single = carrier.Kind == Primitive.Single;
        return b.Convert(b.Call(RuntimeRefs.CobolFloat.StoreChecked, null, value, b.Constant(Bool, single)), carrier,
            single ? ConversionKind.NumericNarrowUnchecked : ConversionKind.Identity);
    }

    /// <summary>The store of a scaled value into a native FIXED-POINT receiver (<c>NumericRenderer.StoreNode</c> narrowed by <c>NumValue.Narrowed</c>, as nodes),
    /// the MOVE's: <c>FixedPointStore.Store</c> aligns the sender's unscaled value at the receiver's
    /// scale, truncating on either end (§2023:14.6.8.2 GR4), and keeps the receiver's digits; an unsigned 16-byte sender's <c>UInt128</c> enters <c>FixedPointStore.StoreU</c>, the
    /// unsigned-wide lane's store. A <c>long</c> or <c>ulong</c> carrier takes the result through <c>Int128</c>'s explicit narrowing, exact since the stored value fits the
    /// receiver's digits; a <c>UInt128</c> carrier through <c>Int128</c>'s explicit operator to <c>UInt128</c>, the reinterpretation of the container's bits that C#
    /// writes as <c>unchecked((UInt128)(…))</c>: the compilation checks no overflow, so the cast calls that same operator (<c>HostNumericNodes.Unsigned16</c> states it so).
    /// A sender's <c>long</c> or <c>ulong</c> enters the <c>Int128</c> parameter through <c>Int128</c>'s implicit widening, written explicit as an argument.</summary>
    internal static EmitExpr Stored(EmitBuilder b, NumValue value, EmitExpr profile, PrimitiveType carrier) => NumValue.Narrowed(b, Truncated(b, value, profile), carrier);

    /// <summary>The <c>Int128</c> <c>FixedPointStore.Store</c> (or <c>StoreU</c> for an unsigned 16-byte value) returns, the value aligned at the receiver's scale with truncation
    /// (§2023:14.6.8.2 GR4).</summary>
    private static EmitExpr Truncated(EmitBuilder b, NumValue value, EmitExpr profile)
    {
        var rounding = b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation);
        return NumValue.IsUnsignedWide(value.Unscaled)
            ? b.Call(StoreUnsigned, null, value.Unscaled, b.Constant(Int, value.Scale), profile, rounding)
            : b.Call(Store, null, NumValue.Widened(b, value.Unscaled) ?? value.Unscaled, b.Constant(Int, value.Scale), profile, rounding);
    }
}
