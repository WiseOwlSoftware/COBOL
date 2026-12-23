// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One numeric store through the rules of the MOVE statement whose receiver can hold a sign apart from its value:
/// the sending operand as the store takes it (<see cref="MoveStore.Sender"/>) and the elementary receiving item. Collected by
/// <c>UsageCollectionPass</c> into <see cref="DataBindState.NumericStores"/> for <c>StorageFormPass</c>'s computed promotion
/// (DESIGN-data-model §2.1.1). Equal by the IDENTITY of the two (<see cref="Identity"/>): one sender node and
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

/// <summary>⛔ THE SIGN OF A NUMERIC STORE, WRITTEN ONCE (DESIGN-data-model §2.1.1). It is the SENDER's at every edition.
/// §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3 GR4b.1: "the sign of the sending operand is placed in the receiving item."
/// §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a: "the sign of the numeric value shall be represented in the receiving
/// operand", where the numeric value is the sender's, the one that "Alignment of the numeric value by decimal point, any
/// necessary zero filling, any truncation of digits" (§2023:14.9.25.4 GR6d) starts from, not their result. So a negative sender
/// whose digits all truncate away leaves a negative zero.
/// <para>Two consumers ask these predicates and neither restates them: <c>StorageFormPass</c> promotes the native sign holders
/// that can be handed a negative zero to their image (<see cref="MayHandNegativeZero"/>, the computed set), and
/// <c>ElementaryMoveConverter.Convert</c> writes the sender's sign into an image-carried sign holder
/// (<see cref="KeepsSendersSign"/>).</para></summary>
internal static class SendersSignStore
{
    /// <summary>A SIGN HOLDER: an elementary signed numeric item of the zoned byte form (USAGE DISPLAY or NATIONAL), whose
    /// sign is a character apart from its digits and so can be negative over a zero magnitude. A BINARY item has no negative
    /// zero, and a PACKED-DECIMAL item's sign nibble is documented as the value's sign (the representation §1985:VI.5.14.4
    /// GR9 leaves to the implementor), so neither is one.</summary>
    public static bool IsSignHolder(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Numeric, Signed: true, IsFloat: false, ByteForm: NumericByteForm.Zoned };

    /// <summary>Can the sending operand be negative? A literal written with a minus sign and a non-zero digit (a literal
    /// is its value, "the algebraic quantity represented by the characters" (§1985:IV.4.2.2.2.2 GR4, §2023:8.3.3.3.2 GR4); no
    /// edition says whether a minus written before a zero is a sign to carry, and this implementation stores <c>-0</c> as a
    /// positive zero, D-EDIT-SIGN-ZERO), a signed numeric
    /// item, a numeric-edited item whose mask holds a sign (its de-edited value "which may be signed", GR4b), and a numeric
    /// function-identifier's value. An unsigned sender generates "a positive sign" (GR4b1), and a
    /// figurative ZERO or an alphanumeric sender is unsigned.</summary>
    public static bool SenderMayBeNegative(BoundOperand sender) => sender switch
    {
        BoundNumericLiteral lit => WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(lit.Text, out var parts) && parts.Negative && !parts.IsZero,
        // A reference-modified sender is alphanumeric (§1985:VI.6.19.4 GR4b.3's unsigned integer), whatever its item.
        BoundFieldOperand { Place.DenotedItem: not null, Place.Item.Pic: { Category: PicCategory.Numeric or PicCategory.NumericEdited, HoldsSign: true } } => true,
        BoundComputedOperand c => c.IsNumericFunctionValue,
        _ => false,
    };

    /// <summary>The emitter's question: does this store write the SENDER's sign into <paramref name="receiver"/>'s image?
    /// Only an image-carried sign holder holds a negative zero; a native one holds a value, and the computed set
    /// (<see cref="MayHandNegativeZero"/>) leaves native only the receivers no store can hand one.</summary>
    public static bool KeepsSendersSign(BoundOperand sender, DataItem receiver) =>
        IsSignHolder(receiver) && receiver.StoreAsImage && SenderMayBeNegative(sender);

    /// <summary>⛔ THE COMPUTED SET'S MEMBERSHIP TEST: can this store hand <paramref name="receiver"/> a negative zero? The
    /// sender may be negative AND either it can lose every non-zero digit in the store (<see cref="MayTruncateToZero"/>) or it
    /// can itself hold a negative zero (<see cref="HoldsNegativeZero"/>: the closure, since a negative zero moved on keeps the
    /// sending operand's sign). Any other store into a sign holder stores a zero only from a zero value, whose sign is
    /// positive, so its receiver stays native. A temporary that HOLDS A FUNCTION'S VALUE (<see cref="HoldsFunctionValue"/>) is
    /// described for that value, so the store into it loses no digit; every other compiler temporary is a receiver like any
    /// other (an object property's temp-2 of §2023:8.4.3.9.4 GR2, the 'temp' of §2023:14.9.25.4 GR1).</summary>
    public static bool MayHandNegativeZero(BoundOperand sender, DataItem receiver) =>
        IsSignHolder(receiver) && !HoldsFunctionValue(sender, receiver) && SenderMayBeNegative(sender)
        && (MayTruncateToZero(sender, receiver) || sender is BoundFieldOperand f && HoldsNegativeZero(f.Place.Item));

    /// <summary>Is <paramref name="receiver"/> the temporary a computed sending value is held in for its consumers? It stands for
    /// no identifier the source writes (<see cref="DataItem.WrittenName"/>), which an object property's temporary does.</summary>
    private static bool HoldsFunctionValue(BoundOperand sender, DataItem receiver) =>
        sender is BoundComputedOperand && receiver is { IsCompilerTemp: true, WrittenName: null };

    /// <summary>Can <paramref name="item"/> hold a negative zero now? An IMAGE-carried sign holder: its characters can be
    /// negative over a zero magnitude, whether a store of the arm, a READ, a group move or INSPECT left them so. Reads the
    /// storage form, so it is asked only after <c>StorageFormPass</c> classified the item.</summary>
    public static bool HoldsNegativeZero(DataItem item) =>
        IsSignHolder(item) && (item.StoreAsImage || item.Storage is StorageForm.TierBWindow);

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
