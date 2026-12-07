// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE MOVE OF A FIXED-POINT NUMERIC VALUE TO AN ELEMENTARY NUMERIC RECEIVER WITH A NATIVE CARRIER, AS EMIT-TREE NODES (kb/Work PB6872; the plan's P1a; DESIGN-emit-tree.md
/// section 4). The statement is one assignment of <c>CobolNum.Store(unscaled, scale, profile, Truncation)</c>, the receiver's alignment by decimal point with truncation
/// on either end (§2023:14.9.25.4 GR6d and §2023:14.6.8.2 GR4), narrowed to a <c>long</c> carrier where the receiver's is one, built from <see cref="PlaceTree"/> for every place and
/// <c>RuntimeRefs</c> for every member, with no hole and no text of its own. It is <c>MoveEmitter.ConvertSource</c>'s numeric arm for these operands, as nodes.
/// <para><b>What it converts.</b> A receiver that is an elementary numeric data item of a fixed-point picture held in its native carrier (<c>long</c> up to 18 digits,
/// <c>Int128</c> past them; not floating-point, not stored as its character image, not an unsigned 8- or 16-byte binary item), and a sender that is a numeric data item
/// of the same kind, a fixed-point numeric literal of up to 18 digits, or a fill that sends a number (§2023:14.9.25.4 GR6d.3.b: a digit-only <c>ALL literal</c> or a figurative
/// constant whose character is a digit; <c>MoveEmitter.FillNumber</c> decides it once for both paths), or the figurative constant ZERO. Every other numeric MOVE keeps
/// <see cref="MoveEmitter"/>'s text, and kb/Work PB6872 states why for each shape: a refusal is the unconverted path and never another meaning.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1 identifies the sending operand before the receiving one; when both identify at run time the stored value is evaluated into a
/// local first, as <see cref="PlaceIdentification.SenderFirst"/> writes it, and otherwise the order is unobservable.</para>
/// </summary>
internal static class NumericMove
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly MethodRef Store = RuntimeRefs.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding;
    private static readonly MethodRef DigitMagnitude = RuntimeRefs.CobolNum.DigitMagnitude_String;
    private static readonly MethodRef WideOfLong = RuntimeRefs.Int128.op_Implicit;
    private static readonly MethodRef LongOfWide = RuntimeRefs.Int128.op_Explicit;

    /// <summary>The statement that stores <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class or a place has no tree.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static bool TryBuild(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || ReceiverCarrier(target) is not { } carrier) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (Sent(ctx, b, tree.Places, sender, target.Item) is not { } value || !tree.Places.TryProfile(target.Item, out var profile)) return false;
        var stored = Stored(b, value, profile, carrier);
        if (!senderFirst || !(ItemIdentification.IdentifiesAtRunTime(sender) && ItemIdentification.IdentifiesAtRunTime(target)))
            return tree.Places.TryWrite(target, stored, out statement);
        var sending = b.NewLocal("__sending", carrier);
        if (!tree.Places.TryWrite(target, b.Load(b.LocalAt(sending)), out var store)) return false;
        statement = b.Block(b.LocalDecl(sending, stored), store);
        return true;
    }

    /// <summary>The carrier of a receiver of the class, or null: an elementary numeric item of a fixed-point picture whose value is its native <c>long</c> (at most 18
    /// digits) or <c>Int128</c> (more) carrier, as <c>ArithmeticEmitter.Narrow</c> keys the store's narrowing. A floating-point item, an item stored as its character
    /// image (a Tier-B window, a whole-group alias, a 1985 or 2002 sign holder that keeps the sender's sign) and an unsigned 8- or 16-byte binary item are not.</summary>
    private static PrimitiveType? ReceiverCarrier(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, IsUnsignedLongBinary: false, IsUnsignedWideBinary: false } pic }
            ? NativeCarrier(target.Item, pic)
            : null;

    /// <summary>The native fixed-point carrier of <paramref name="item"/>, or null for any other: the binder's carrier (<see cref="CarrierTypes"/>), held to the digit count
    /// the store's narrowing reads.</summary>
    private static PrimitiveType? NativeCarrier(DataItem item, PicInfo pic) => CarrierTypes.Of(item.Carrier) switch
    {
        PrimitiveType { Kind: Primitive.Int64 } when pic.Digits <= 18 => Long,
        PrimitiveType { Kind: Primitive.Int128 } when pic.Digits > 18 => Wide,
        _ => null,
    };

    /// <summary>The sending value, <c>NumericRenderer.AsNum</c>'s scaled value (or <c>MoveEmitter.FillNumber</c>'s, which the text asks first) as nodes; null for a sender of
    /// no other class or a place with no tree.</summary>
    private static NumValue? Sent(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (MoveEmitter.FillNumber(ctx, sender, target) is var (digits, scale))
            return new NumValue(digits.Length <= 18 ? b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture))
                : b.Call(DigitMagnitude, null, b.Constant(new PrimitiveType(Primitive.String), digits)), scale);
        switch (sender)
        {
            case BoundNumericLiteral literal:
                return Literal(b, literal.Text);
            case BoundFigurative { Kind: 'Z' }:   // ZERO in a numeric context is the value zero (NumericRenderer's figurative arm)
                return new NumValue(b.Constant(Long, 0L), 0);
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
                when field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, IsUnsignedLongBinary: false, IsUnsignedWideBinary: false, LocaleEdit: null } pic }
                && NativeCarrier(field.Place.Item, pic) is not null:
                return places.TryRead(field.Place, out var read) ? new NumValue(read, pic.Scale) : null;
            default:
                return null;
        }
    }

    /// <summary>A fixed-point literal's unscaled value and scale, <c>EmitText.UnscaledLit</c>'s pair, while it fits a <c>long</c>; null for a floating-point literal (its exact value
    /// is the SDIDI's, <c>NumericRenderer.LiteralNum</c>) and for one of more than 18 digits (an <c>Int128</c> the C# printer has no constant for).</summary>
    private static NumValue? Literal(EmitBuilder b, string text)
    {
        if (NumericLiteral.IsFloatingPointForm(text) && NumericLiteral.TryParseExact(text, out _, out _)) return null;
        if (!NumericLiteral.TryUnscaledParts(text, out string digits, out int scale)) return null;
        if (digits.TrimStart('-').TrimStart('0').Length > 18) return null;
        return new NumValue(b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture)), scale);
    }

    /// <summary>The value the receiver stores: <c>CobolNum.Store</c> aligns the sender's unscaled value at the receiver's scale, truncating on either end
    /// (§2023:14.6.8.2 GR4), and keeps the receiver's digits; a <c>long</c> carrier takes the result through <c>Int128</c>'s explicit narrowing, exact since the stored value has
    /// at most 18 digits. The sender's <c>long</c> enters the <c>Int128</c> parameter through the implicit widening, written explicit as an argument (B2).</summary>
    private static EmitExpr Stored(EmitBuilder b, NumValue value, EmitExpr profile, PrimitiveType carrier)
    {
        var unscaled = EmitTypeText.Is(value.Unscaled.Type, Primitive.Int64)
            ? b.Convert(value.Unscaled, Wide, ConversionKind.UserDefined, false, WideOfLong)
            : value.Unscaled;
        var store = b.Call(Store, null, unscaled, b.Constant(Int, value.Scale), profile,
            b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation));
        return carrier.Kind == Primitive.Int64 ? b.Convert(store, Long, ConversionKind.UserDefined, false, LongOfWide) : store;
    }
}
