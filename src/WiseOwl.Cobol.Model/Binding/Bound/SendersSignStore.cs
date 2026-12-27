// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One numeric store through the rules of the MOVE statement whose receiver can hold a sign apart from its value:
/// the sending operand as the store takes it (<see cref="MoveStore.Sender"/>) and the elementary receiving item. Collected by
/// <c>UsageCollectionPass</c> into <c>DataBindState.NumericStores</c> for <c>StorageFormPass</c>'s computed promotion.
/// Equal by the identity of the two (<see cref="Identity"/>): one sender node and
/// one item are one store, whatever their structural equality says.</summary>
public readonly record struct NumericStore(BoundOperand Sender, DataItem Receiver)
{
    /// <summary>Reference identity of both halves, the fact set's comparer.</summary>
    public static readonly IEqualityComparer<NumericStore> Identity = new IdentityComparer();

    private sealed class IdentityComparer : IEqualityComparer<NumericStore>
    {
        public bool Equals(NumericStore a, NumericStore b) =>
            ReferenceEquals(a.Sender, b.Sender) && ReferenceEquals(a.Receiver, b.Receiver);

        public int GetHashCode(NumericStore s) =>
            HashCode.Combine(RuntimeHelpers.GetHashCode(s.Sender), RuntimeHelpers.GetHashCode(s.Receiver));
    }
}

/// <summary>The sign of a numeric store, written once. It is the sender's at every edition.
/// §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3 GR4b.1: "the sign of the sending operand is placed in the receiving item."
/// §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a: "the sign of the numeric value shall be represented in the receiving
/// operand", where the numeric value is the sender's, the one that "Alignment of the numeric value by decimal point, any
/// necessary zero filling, any truncation of digits" (§2023:14.9.25.4 GR6d) starts from, not their result. So a negative sender
/// whose digits all truncate away leaves a negative zero.
/// <para>The binder's passes and the lowering ask these predicates rather than restate the rule. For example,
/// <c>StorageFormPass</c> promotes to their image the native sign holders that can be handed a negative zero
/// (<see cref="MayHandNegativeZero"/>, the computed set), and the numeric store lowering (<c>ElementaryMoveConverter</c>,
/// <c>NumericMove</c>) writes the sender's sign into an image-carried sign holder (<see cref="KeepsSendersSign"/>).</para></summary>
internal static class SendersSignStore
{
    /// <summary>A sign holder: an elementary signed numeric item whose sign has a place apart from its digits and so can be
    /// negative over a zero magnitude: the zoned byte form (USAGE DISPLAY or NATIONAL), and PACKED-DECIMAL, whose sign nibble
    /// is C for positive and D for negative (DOC-A.1-215). A BINARY item is two's complement (DOC-A.1-205), which has one zero.
    /// A floating-point item has a negative zero in its native carrier (<see cref="CanSendNegativeZero"/>), so it needs
    /// no image and is no sign holder here.</summary>
    public static bool IsSignHolder(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Numeric, Signed: true, IsFloat: false, ByteForm: NumericByteForm.Zoned or NumericByteForm.Packed };

    /// <summary>Can the sending operand be negative? A literal written with a minus sign, <c>-0</c> included: operational
    /// signs "are associated with signed numeric data items and signed numeric literals to indicate their algebraic properties"
    /// (§1985:IV.4.3.5, §2023:8.5.1.5), so a signed literal's sign is the one it is written with; a signed numeric
    /// item, a numeric-edited item whose mask holds a sign (its de-edited value "which may be signed", GR4b), and a numeric
    /// function-identifier's value. An unsigned sender generates "a positive sign" (GR4b1), and a
    /// figurative ZERO or an alphanumeric sender is unsigned.</summary>
    public static bool SenderMayBeNegative(BoundOperand sender) => sender switch
    {
        BoundNumericLiteral lit => WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(lit.Text, out var parts) && parts.Negative,
        // A reference-modified sender is alphanumeric (§1985:VI.6.19.4 GR4b.3's unsigned integer), whatever its item.
        BoundFieldOperand { Place.DenotedItem: not null, Place.Item.Pic: { Category: PicCategory.Numeric or PicCategory.NumericEdited, HoldsSign: true } } => true,
        BoundComputedOperand c => c.IsNumericFunctionValue,
        _ => false,
    };

    /// <summary>The emitter's question: does this store write the sender's sign into <paramref name="receiver"/>'s image?
    /// Only an image-carried sign holder holds a negative zero; a native one holds a value, and the computed set
    /// (<see cref="MayHandNegativeZero"/>) leaves native only the receivers no store can hand one.</summary>
    public static bool KeepsSendersSign(BoundOperand sender, DataItem receiver) =>
        IsSignHolder(receiver) && receiver.StoreAsImage && SenderMayBeNegative(sender);

    /// <summary>The computed set's membership test: can this store hand <paramref name="receiver"/> a negative zero? The
    /// sender may be negative and either it can lose every non-zero digit in the store (<see cref="MayTruncateToZero"/>) or it
    /// can itself be a negative zero (<see cref="CanSendNegativeZero"/>: a negative zero moved on keeps the sending operand's
    /// sign, so the set is closed over chains of stores). Any other store into a sign holder stores a zero only from a zero value,
    /// whose sign is positive, so its receiver stays native. A temporary that holds a function's value (<see cref="HoldsFunctionValue"/>) is
    /// described for that value, so the store into it loses no digit; every other compiler temporary is a receiver like any
    /// other (an object property's temp-2 of §2023:8.4.3.9.4 GR2, the 'temp' of §2023:14.9.25.4 GR1).</summary>
    public static bool MayHandNegativeZero(BoundOperand sender, DataItem receiver) =>
        IsSignHolder(receiver) && !HoldsFunctionValue(sender, receiver) && SenderMayBeNegative(sender)
        && (MayTruncateToZero(sender, receiver) || CanSendNegativeZero(sender));

    /// <summary>Is <paramref name="receiver"/> the temporary a computed sending value is held in for its consumers? It stands for
    /// no identifier the source writes (<see cref="DataItem.WrittenName"/>), which an object property's temporary does.</summary>
    private static bool HoldsFunctionValue(BoundOperand sender, DataItem receiver) =>
        sender is BoundComputedOperand && receiver is { IsCompilerTemp: true, WrittenName: null };

    /// <summary>Can <paramref name="item"/> hold a negative zero now? An image-carried sign holder can: its characters can be
    /// negative over a zero magnitude, whether a numeric store, a READ, a group move or INSPECT left them so. Reads the
    /// storage form, so it is asked only after <c>StorageFormPass</c> classified the item.</summary>
    public static bool HoldsNegativeZero(DataItem item) =>
        IsSignHolder(item) && (item.StoreAsImage || item.Storage is StorageForm.TierBWindow);

    /// <summary>Can the sending operand itself be a negative zero, before any store truncates it? A literal written <c>-0</c>; an
    /// item that holds one (<see cref="HoldsNegativeZero"/>; a floating-point item's zero has the sign bit of ISO/IEC 60559); and a
    /// function that returns the content of such an argument (<see cref="ReturnsNegativeZeroContent"/>). Asked after the storage
    /// forms are classified. It is also the emitter's question for a floating-point receiver, whose store by value alone would lose
    /// that sign: "When a signed numeric item is the receiving item, the sign of the numeric value shall be represented in the
    /// receiving operand" (§2023:14.9.25.4 GR6d.2.a), and the native <c>float</c> or <c>double</c> represents it.</summary>
    public static bool CanSendNegativeZero(BoundOperand sender) => sender switch
    {
        BoundNumericLiteral lit => IsNegativeZero(lit.Text),
        BoundFieldOperand { Place: { DenotedItem: not null, Item: var item } } => HoldsNegativeZero(item) || item is { IsGroup: false, Pic.IsFloat: true },
        BoundComputedOperand { IsNumericFunctionValue: true, Expr: BoundIntrinsicCall call } => ReturnsNegativeZeroContent(call),
        _ => false,
    };

    /// <summary>Is <paramref name="literal"/> a numeric literal written with a minus sign whose every digit is zero?</summary>
    public static bool IsNegativeZero(string literal) =>
        WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(literal, out var parts) && parts.Negative && parts.IsZero;

    /// <summary>Does the function return the content of an argument that can be a negative zero? MAX and MIN: "The returned value is
    /// the content of the argument-1 having the greatest value" (§2023:15.59.4 RV1; "the least value", §2023:15.63.4 RV1), and MEDIAN of an
    /// odd number of arguments ("the content of the argument whose value is the middle value", §2023:15.61.1). The content is the argument's, its sign included. Every other numeric function forms
    /// a value, whose zero is positive. The number of arguments an ALL subscript gives is the run time's
    /// (<c>StatisticalFunctions.MedianExact</c> answers for both).</summary>
    public static bool ReturnsNegativeZeroContent(BoundIntrinsicCall call) =>
        (call.Sig.Name is "MAX" or "MIN"
            || call.Sig.Name is "MEDIAN" && (call.Args.Count % 2 != 0 || call.Args.Any(a => a is BoundFieldOperand { Place: TableAllPlace })))
        && call.Args.Any(CanSendNegativeZero);

    /// <summary>Is the store a copy between two sign holders of one description, each held as its characters (USAGE DISPLAY or NATIONAL) or its bytes
    /// (PACKED-DECIMAL)? "When the receiving data item is
    /// described with the same usage specification as the sending operand, the data in the sending operand is transferred to the
    /// receiving data item without change" (§2014:14.9.24.3 GR6c, §2023:14.9.25.4 GR6c), and 1985 and 2002 convert only what is "necessary"
    /// (§1985:VI.6.19.4 GR4, §2002:14.8.24.3 GR4), so the content is copied: a positive sign written with no over-punch stays as it is, and so does
    /// the sign nibble. A receiver held natively has a
    /// sender held natively (<see cref="MayHandNegativeZero"/> promotes it otherwise), whose value is its whole content. An unsigned item needs no
    /// copy: valid content is the one representation of its value.</summary>
    public static bool IsContentCopy(BoundOperand sender, DataItem receiver) =>
        sender is BoundFieldOperand { Place: not TableAllPlace and { DenotedItem: not null, Item: var from } }
        && HoldsNegativeZero(from) && HoldsNegativeZero(receiver)
        && from.Pic is { } s && receiver.Pic is { } r && PicInfo.SameStoredForm(s, r) && s.Scale == r.Scale;

    /// <summary>Can the store lose every non-zero digit of the sender? The receiver keeps the digit positions of decimal
    /// exponent <c>-Scale</c> through <c>Digits - Scale - 1</c> (alignment by decimal point, §1985:VI.6.19.4 GR4b, with
    /// truncation at either end); a sender with a digit position outside that window can store zero from a non-zero value. A
    /// literal is decided on its own non-zero digits; a function-identifier's value has no picture and a numeric-edited
    /// sender's digit positions are its mask's, so each may.</summary>
    public static bool MayTruncateToZero(BoundOperand sender, DataItem receiver)
    {
        var r = receiver.Pic!;
        int lo = -r.Scale, hi = r.Digits - r.Scale - 1;
        return sender switch
        {
            BoundNumericLiteral lit => !WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(lit.Text, out var parts) || parts.IsFloating
                || NonZeroDigitExponents(parts).All(e => e < lo || e > hi),
            BoundFieldOperand { Place.Item.Pic: { Category: PicCategory.Numeric } s } => -s.Scale < lo || s.UnscaledDigitBound - s.Scale - 1 > hi,
            _ => true,
        };
    }

    /// <summary>The decimal exponent of each non-zero digit of a fixed-point literal (<c>-100</c> → 2; <c>-0.4</c> → -1), read
    /// from the one numeric-literal split.</summary>
    private static IEnumerable<int> NonZeroDigitExponents(WiseOwl.Cobol.Frontend.Common.NumericLiteralParts literal)
    {
        int integerDigits = literal.Digits.Length - literal.Scale;
        var exponents = new List<int>();
        for (int position = 0; position < literal.Digits.Length; position++)
            if (literal.Digits[position] != '0') exponents.Add(integerDigits - 1 - position);
        return exponents;
    }
}
