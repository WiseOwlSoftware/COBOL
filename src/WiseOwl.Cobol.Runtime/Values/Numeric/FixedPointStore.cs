// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The store of a fixed-point value in its receiver: the value is aligned at the receiver's scale by
/// <see cref="CobolNum"/>'s carrier arithmetic and committed by the receiver's own capacity (its <see cref="NumProfile"/>), either
/// truncating (ISO §2023:14.9.25.4 GR6, a MOVE or a statement with no SIZE ERROR checking) or checked (§2023:14.7.5).
/// </summary>
[GeneratedCodeCallable]
public static class FixedPointStore
{
    /// <summary>
    /// Store an arithmetic result (the unscaled integer <paramref name="value"/> at <paramref name="valueScale"/>)
    /// into the receiver: rescale to the receiver's scale (rounding with <paramref name="mode"/>), drop any
    /// high-order digits beyond the picture (the no-ON-SIZE-ERROR behavior), and apply the unsigned-magnitude rule
    /// for an unsigned receiver (ISO §2023:14.9.25.4 GR6d.2.b). Returns the receiver's stored unscaled integer.
    /// <para>This is the determination <c>docs/conformance</c> DOC-A.1-70 documents for a §2023:14.7.5 case-3 size error
    /// with no SIZE ERROR phrase and EC-SIZE checking off (§2023:14.7.5 no-phrase rule 4 names the condition;
    /// §2023:14.6.13.1.3 GR8 hands the disposition to the implementor): "execution continues and the resultant
    /// identifier receives the LOW-ORDER digits of the result aligned at its scale". It is the same rule for a
    /// MOVE, whose §2023:14.6.8.2 GR4 alignment is "transferred to the receiving digits with zero fill or truncation on
    /// either end".</para>
    /// <para>Why the widening is split by capacity discipline. "Low-order digits" is a decimal
    /// statement for a DISPLAY/COMP/PACKED receiver and the container's two's-complement residue for a
    /// BinaryCapacity one; neither is "the Int128 carrier's binary wrap, then a decimal mod". Aligning through the
    /// plain <see cref="CobolNum.Rescale"/> and then taking the decimal mod would compose the two:
    /// <c>COMPUTE WC = 1000000000000000000000000000000</c> into <c>PIC S9(9)V9(9)</c> would store
    /// the low digits of 10^39 wrapped modulo 2^128, where the result's low-order 18
    /// digits are all zero. <see cref="CobolNum.RescaleStoreCap"/> drops the digits a ≤38-digit store could never use
    /// before the multiply, so the composition is exact: 10^D divides 10^38 for every D ≤ 38, hence
    /// (v·10^s mod 10^38) mod 10^D = v·10^s mod 10^D. The BinaryCapacity arm keeps <see cref="CobolNum.Rescale"/>, whose
    /// carrier wrap is modulo 2^128 and therefore already exact modulo the container's 2^bits.
    /// <see cref="StoreU"/> makes the same split through the capacity argument it passes.</para>
    /// </summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 Store(Int128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStore(value, valueScale, receiver, mode, out Int128 exact), exact);
        // Native two's-complement width (COMP-5 / BINARY-CHAR family): 2^bits divides the carrier's own 2^128 wrap, so
        // the plain alignment's residue is exact without a decimal cap.
        Int128 aligned = receiver.Truncation == NumericTruncation.BinaryCapacity
            ? CobolNum.Rescale(value, valueScale, receiver.FractionScale, mode)
            : CobolNum.RescaleStoreCap(value, valueScale, receiver.FractionScale, mode);
        return Commit(aligned, receiver);
    }

    /// <summary>Store a STANDARD-DECIMAL intermediate (§2023:8.8.1.5) into the receiver: the §2023:14.7 final transfer,
    /// the SDIDI rescales to the receiver's scale with the statement's ROUNDED <paramref name="mode"/>, then the
    /// normal capacity rules apply.</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 Store(CobolDec value, in NumProfile receiver, CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStore(value, receiver, mode, out Int128 exact), exact);
        // The unsigned 16-byte container: its magnitude range [0, 2^128) is past the Int128 landing.
        if (HoldsPastInt128(receiver))
            return unchecked((Int128)value.ToUnscaledMagnitude(receiver.FractionScale, mode, checkedTransfer: false));
        return Commit(receiver.Truncation == NumericTruncation.BinaryCapacity
            ? value.ToUnscaledBits(receiver.FractionScale, mode, 8 * receiver.StorageLength) : value.ToUnscaled(receiver.FractionScale, mode), receiver);
    }

    /// <summary>The unchecked store under ROUNDED mode is PROHIBITED: the checked store's answer, or the raise of §2023:14.7.4.3 GR7. "Cannot be represented
    /// exactly in the resultant identifier" is asked of the whole value, so one with more integer digits than the receiver (12345 into PIC 9(3)) is refused as one with
    /// more fraction digits is, and no digit of it is stored whether or not checking is enabled (docs/conformance DOC-A.1-70). The statement's keep
    /// (<c>SizeErrorScope.KeepsOnProhibitedInexact</c>) takes the raise, and the resultant is unchanged.</summary>
    private static Int128 ExactOnly(bool represented, Int128 stored) => represented ? stored : throw CobolSizeError.ProhibitedInexact();

    /// <summary>
    /// Store an arithmetic result with SIZE ERROR checking (ISO §2023:14.7.5 phase-b): rescale to the receiver scale
    /// (rounding with <paramref name="mode"/>) and bounds-check against the picture before committing. Returns
    /// <c>false</c> (leaving <paramref name="stored"/> meaningless and the receiver to be left unchanged by the
    /// caller) when (a) the rescaled value's magnitude exceeds the receiver's digit capacity (high-order overflow,
    /// §2023:14.7.5 case 3), or (b) <paramref name="mode"/> is <see cref="CobolRounding.Prohibited"/> and the rescale is
    /// inexact (a nonzero fraction would be dropped, §2023:14.7.4.3 GR7). Otherwise stores the value (unsigned-magnitude
    /// rule applied, §2023:14.9.25.4 GR6d.2.b) and returns <c>true</c>. This is the checked sibling of <see cref="Store(Int128, int, in NumProfile, CobolRounding)"/>, used
    /// only when an ON SIZE ERROR phrase is present.
    /// <para>The capacity check must never look at a wrapped alignment. The widening multiply
    /// in <see cref="CobolNum.Rescale"/> wraps in the carrier, and a wrap can land back inside the receiver's capacity, so
    /// the check would pass exactly the magnitudes it exists to catch. <see cref="CobolNum.WideningFits"/>
    /// is therefore consulted first.</para>
    /// </summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    /// <param name="stored">The new content of the item, unscaled: the digits without the decimal point. Not to be used when
    /// the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool TryStore(Int128 value, int valueScale, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        // PROHIBITED: an inexact rescale is a size error regardless of capacity (§2023:14.7.4.3 GR7), receiver unchanged.
        if (mode == CobolRounding.Prohibited && CobolNum.IsInexactAtScale(value, valueScale, receiver.FractionScale))
            return false;

        // §2023:14.7.5 case 3 on the alignment itself: a widening the Int128 carrier cannot form is further from zero
        // than any fixed-point receiver permits, and storing rule 2 leaves the receiver unchanged.
        if (!CobolNum.WideningFits(value, receiver.FractionScale - valueScale)) return false;

        return TryCommit(CobolNum.Rescale(value, valueScale, receiver.FractionScale, mode), receiver, out stored);
    }

    /// <summary>The SIZE-ERROR-checked sibling of the SDIDI store: false on capacity overflow or a
    /// PROHIBITED-inexact transfer (receiver to be left unchanged by the caller).</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    /// <param name="stored">The new content of the item, unscaled: the digits without the decimal point. Not to be used when
    /// the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool TryStore(CobolDec value, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        if (HoldsPastInt128(receiver))
        {
            // The unsigned 16-byte container: every magnitude below 2^128 is in its range (DOC-A.1-208),
            // so only the PROHIBITED-inexact transfer (§2023:14.7.4.3 GR7) and a value past every container fail.
            try { stored = unchecked((Int128)value.ToUnscaledMagnitude(receiver.FractionScale, mode, checkedTransfer: true)); }
            catch (CobolSizeError) { return false; }
            return true;
        }
        Int128 v;
        // The checked transfer: a magnitude past the Int128 carrier is a size error here, never the
        // low-order digits the unchecked ToUnscaled keeps: those can be 0 (10 ** 100), pass the capacity check
        // below and be stored, running NOT ON SIZE ERROR.
        try { v = value.ToUnscaledChecked(receiver.FractionScale, mode); }
        catch (CobolSizeError) { return false; }   // PROHIBITED-inexact transfer (§2023:14.7.4.3 GR7) or the §2023:14.7.5 case-3 overflow
        return TryCommit(v, receiver, out stored);
    }

    /// <summary>Does this receiver's container hold a value past <see cref="Int128.MaxValue"/>: an unsigned 16-byte
    /// radix-2 item of the BinaryCapacity discipline (<see cref="NumProfile.ImageExceedsInt128"/>; DOC-A.1-208 gives
    /// the item its full container)? The one test the SDIDI landings and <see cref="TryCommitU"/> ask for their unsigned arm.</summary>
    private static bool HoldsPastInt128(in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity && receiver.ImageExceedsInt128;

    /// <summary>The raising final transfer: the store for a receiver whose statement has EC-SIZE checking
    /// enabled but no <c>ON SIZE ERROR</c> flag to latch, because the store is not inside an arithmetic
    /// statement at all. The two dispositions of a §2023:14.7.5 case-3 overflow are already written
    /// once each: <see cref="Store(Int128, int, in NumProfile, CobolRounding)"/> is the checking-OFF one
    /// (<c>docs/conformance</c> DOC-A.1-70, the result's low-order digits) and
    /// <see cref="TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/> is the phrase-driven one
    /// (false ⇒ the receiver is left unchanged). This is the third caller shape, and it is an expression:
    /// §2023:14.7.5's no-phrase rule 4 ("if the result of the arithmetic statement is a value further from zero
    /// than permitted for the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set
    /// to exist") with the disposition of §2023:14.6.13.1.3, which for this implementation is a
    /// <see cref="CobolSizeError"/> the enclosing statement's fatal-ambient guard dispatches
    /// (<c>EcCheckingEmitter.Gates</c>).
    /// <para>Its callers include the activating element's §2023:14.2.3 GR9/GR10 argument crossings ("if the formal
    /// parameter is numeric, a COMPUTE statement without the ROUNDED phrase") on the CALL lane (through
    /// <c>CobolArgAdapt.LandForFormal</c>) and the INVOKE lane (<c>InvokeArgumentEmitter</c>), and the report
    /// writer's implicit COMPUTE (<c>ReportLineEmitter</c>, <c>ReportSumEmitter</c>), none of which has
    /// a SIZE ERROR phrase. A crossing is compiled as this store when EC-SIZE-TRUNCATION checking is enabled
    /// at the activating statement and as the plain <see cref="Store(Int128, int, in NumProfile, CobolRounding)"/>
    /// when it is not: the same compile-time kernel selection the arithmetic store makes.</para></summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 StoreOrRaise(Int128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStore(value, valueScale, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The STANDARD-DECIMAL lane of <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>:
    /// the §2023:14.7 final transfer of an SDIDI intermediate (§2023:8.8.1.5).</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 StoreOrRaise(CobolDec value, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStore(value, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The unsigned-wide lane of <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>
    /// (the value is a <see cref="UInt128"/>; the method is named apart, never an overload, because an int constant
    /// converts implicitly to both wide types).</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 StoreUOrRaise(UInt128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStoreU(value, valueScale, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The one message for every <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>
    /// lane (ISO §2023:14.7.5 case 3 + no-phrase rule 4).</summary>
    private static CobolSizeError SizeTruncation(in NumProfile receiver) =>
        CobolSizeError.Truncation($"the value is further from zero than the {receiver.Digits}-digit receiving item permits "
            + "(ISO §2023:14.7.5 GR3 — EC-SIZE-TRUNCATION)");

    /// <summary>Store an unsigned wide value (a 16-byte unsigned COMP-5 item's full-container value, or the
    /// HIGHEST-ALGEBRAIC fold of one, §2023:15.43.4 RV2) into the receiver: rescale to the receiver's scale, then the
    /// receiver's capacity discipline. The unsigned-magnitude rule (§2023:14.9.25.4 GR6d.2.b) is a no-op: the sending
    /// value is non-negative. Returns the stored unscaled integer; for a 16-byte BinaryCapacity receiver the
    /// return is the container's two's-complement bits (see <see cref="WrapBinary"/>): the emitted
    /// <c>unchecked((UInt128))</c> store cast reinterprets exactly.</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    [GeneratedCodeCallable]
    public static Int128 StoreU(UInt128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStoreU(value, valueScale, receiver, mode, out Int128 exact), exact);
        UInt128 capacity = receiver.Truncation == NumericTruncation.BinaryCapacity
            ? BinaryModulusU(8 * receiver.StorageLength) : CobolNum.Pow10U(receiver.Digits);
        return CommitU(CobolNum.RescaleU(value, valueScale, receiver.FractionScale, mode, capacity), receiver);
    }

    /// <summary>The SIZE-ERROR-checked sibling of <see cref="StoreU"/>: false on capacity overflow or a
    /// PROHIBITED-inexact transfer (receiver left unchanged by the caller).</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="receiver">The numeric description of the receiving item.</param>
    /// <param name="mode">The rounding of the digits the item has no position for.</param>
    /// <param name="stored">The new content of the item, unscaled: the digits without the decimal point. Not to be used when
    /// the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool TryStoreU(UInt128 value, int valueScale, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        if (mode == CobolRounding.Prohibited && CobolNum.IsInexactAtScale(value, valueScale, receiver.FractionScale))
            return false;   // inexact narrowing under PROHIBITED (§2023:14.7.4.3 GR7)
        // Align exactly for the range check: a widening beyond UInt128 already exceeds every capacity below it.
        int up = receiver.FractionScale - valueScale;
        if (!CobolNum.WideningFitsU(value, up)) return false;
        UInt128 v = up > 0 ? value * CobolNum.Pow10U(up)
                  : up < 0 ? CobolNum.Narrowed(value, -up, mode)
                  : value;
        return TryCommitU(v, receiver, out stored);
    }

    /// <summary>2^bits as a <see cref="UInt128"/> capacity modulus, with <c>0</c> encoding the full 2^128 (which
    /// <see cref="UInt128"/> cannot represent; a C# shift count is masked, so <c>1 &lt;&lt; 128</c> would silently
    /// be 1, which this helper exists to prevent).</summary>
    private static UInt128 BinaryModulusU(int bits) => bits >= 128 ? 0 : (UInt128)1 << bits;

    // ── The receiver's capacity discipline: one truncating commit and one checked commit over a value
    // already aligned at the receiver's scale. The capacity of a receiver is a property of its NumProfile, never of the
    // carrier the result arrived on: every Store / TryStore / StoreOrRaise lane (Int128, the SDIDI's CobolDec, the
    // unsigned-wide UInt128) does only its own alignment and ends here, and the class test's range half
    // (NumericImage.IsNumericImage, its binary and packed arms) asks the same Fits. ──────────

    /// <summary>Whether a value aligned at the receiver's scale is within the receiver's capacity: the §2023:14.7.5 GR3
    /// test ("further from zero than permitted for the associated resultant data item"). A BinaryCapacity receiver
    /// (COMP-5 / the BINARY-CHAR family) is bounded by the native two's-complement range of its byte width
    /// (§2023:13.18.60.4 GR12 for the BINARY-CHAR family, DOC-A.1-208 for COMP-5, <see cref="InBinaryRange"/>); every other by its digit count, 10^Digits.
    /// MinValue-safe: the digit bound is taken on <see cref="DecUnscaled.UAbs"/>, never <c>Int128.Abs</c>.</summary>
    internal static bool Fits(Int128 aligned, in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity
            ? InBinaryRange(aligned, receiver)
            : DecUnscaled.UAbs(aligned) < (UInt128)CobolNum.Pow10Wide(receiver.Digits);

    /// <summary>The truncating commit: the no-ON-SIZE-ERROR disposition (<c>docs/conformance</c> DOC-A.1-70: the
    /// low-order digits): a BinaryCapacity receiver keeps the container's residue (<see cref="WrapBinary"/>), every other
    /// the value modulo 10^Digits; an unsigned receiver then stores the magnitude (§2023:14.9.25.4 GR6d.2.b).</summary>
    private static Int128 Commit(Int128 aligned, in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity
            ? WrapBinary(aligned, receiver)
            : StoredSign(aligned % CobolNum.Pow10Wide(receiver.Digits), receiver);

    /// <summary>The checked commit: the ON SIZE ERROR disposition (§2023:14.7.5 storing rule 2, the receiver unchanged): false when the value
    /// does not <see cref="Fits"/> (the caller leaves the receiver unchanged), else the stored value with the
    /// unsigned-magnitude rule applied.</summary>
    private static bool TryCommit(Int128 aligned, in NumProfile receiver, out Int128 stored)
    {
        bool fits = Fits(aligned, receiver);
        stored = fits ? StoredSign(aligned, receiver) : 0;
        return fits;
    }

    /// <summary>The unsigned-magnitude rule (§2023:14.9.25.4 GR6d.2.b: "When an unsigned numeric item is the receiving item,
    /// the absolute value of the sending value is used") on a value inside the receiver's capacity, as the container's
    /// bits (<see cref="BinaryMagnitude"/>: total over <see cref="Int128"/>, and equal to the magnitude below 2^127).</summary>
    private static Int128 StoredSign(Int128 v, in NumProfile receiver) => receiver.Signed ? v : BinaryMagnitude(v);

    /// <summary>The unsigned-wide lane's entry to <see cref="Commit"/>: a value past <see cref="Int128.MaxValue"/> is
    /// reduced to what the receiver keeps first, a 16-byte container keeps it whole as its two's-complement bits,
    /// a narrower container its residue modulo 2^bits, a digit-count receiver its low-order 38 digits (10^Digits
    /// divides 10^38).</summary>
    private static Int128 CommitU(UInt128 aligned, in NumProfile receiver)
    {
        if (aligned > (UInt128)Int128.MaxValue)
        {
            bool binary = receiver.Truncation == NumericTruncation.BinaryCapacity;
            if (binary && 8 * receiver.StorageLength >= 128) return unchecked((Int128)aligned);
            aligned %= binary ? BinaryModulusU(8 * receiver.StorageLength) : CobolNum.Pow10U(38);
        }
        return Commit((Int128)aligned, receiver);
    }

    /// <summary>The unsigned-wide lane's entry to <see cref="TryCommit"/>: only an UNSIGNED 16-byte container holds a
    /// value past <see cref="Int128.MaxValue"/> (<see cref="HoldsPastInt128"/>; DOC-A.1-208), as its bits; it exceeds
    /// every other capacity (10^38 − 1 and 2^127 − 1 are both below it).</summary>
    private static bool TryCommitU(UInt128 aligned, in NumProfile receiver, out Int128 stored)
    {
        if (aligned <= (UInt128)Int128.MaxValue) return TryCommit((Int128)aligned, receiver, out stored);
        bool fits = HoldsPastInt128(receiver);
        stored = fits ? unchecked((Int128)aligned) : 0;
        return fits;
    }

    /// <summary>Reduce an unscaled value to the native two's-complement range of a BinaryCapacity receiver's
    /// storage width: the deterministic no-ON-SIZE-ERROR truncation for COMP-5 / the BINARY-CHAR family (the
    /// width analog of the DigitCount path's <c>%= 10^Digits</c>). A signed receiver folds by modulo 2^bits into
    /// [-2^(bits-1), 2^(bits-1)) (exactly a native sbyte/short/int/long cast); an unsigned receiver stores the
    /// magnitude (ISO §2023:14.9.25.4 GR6d.2.b) reduced modulo 2^bits into [0, 2^bits). §2023:13.18.60.4 GR12 and GR21 for the BINARY-CHAR family, DOC-A.1-208 for COMP-5.
    /// <para>The 16-byte tier returns container bits and is handled apart: a C# <c>Int128</c> shift count is
    /// masked to 7 bits, so <c>1 &lt;&lt; 128</c> would give modulus 1. At bits = 128 the container range equals (unsigned: doubles) the <c>Int128</c> domain, so
    /// the residue is returned as the container's two's-complement bits: an unsigned 16-byte receiver's stored
    /// value in [2^127, 2^128) lands with its high bit in the sign position, and the emitted store's
    /// <c>unchecked((UInt128))</c> cast reinterprets it exactly. The magnitude of <c>Int128.MinValue</c> (2^127,
    /// which <c>Int128.Abs</c> cannot represent) is exactly its own bit pattern.</para></summary>
    internal static Int128 WrapBinary(Int128 value, in NumProfile receiver)
    {
        int bits = 8 * receiver.StorageLength;
        if (bits >= 128)
            return receiver.Signed ? value                          // Int128 IS the signed 16-byte container
                 : BinaryMagnitude(value);                           // |MinValue| = 2^127: its own bit pattern
        Int128 modulus = (Int128)1 << bits;
        if (!receiver.Signed)
            return (Int128)(DecUnscaled.UAbs(value) % (UInt128)modulus);    // |MinValue| = 2^127, reduced like any other
        Int128 m = ((value % modulus) + modulus) % modulus;   // non-negative residue in [0, 2^bits)
        return m >= (modulus >> 1) ? m - modulus : m;          // fold the high half to the negative range
    }

    /// <summary>Whether a value fits the native two's-complement range of a BinaryCapacity receiver's storage
    /// width, the SIZE ERROR test for COMP-5 / the BINARY-CHAR family: signed [-2^(bits-1), 2^(bits-1));
    /// unsigned magnitude [0, 2^bits) (§2023:13.18.60.4 GR12 for the BINARY-CHAR family, DOC-A.1-208 for COMP-5; §2023:14.9.25.4 GR6d.2.b for the unsigned-magnitude rule).
    /// At bits = 128 every <c>Int128</c> value is in range, signed because the domains coincide, unsigned
    /// because every magnitude ≤ 2^127 &lt; 2^128. That case returns early, since a masked
    /// <c>1 &lt;&lt; 128</c> shift would give a modulus of 1.</summary>
    private static bool InBinaryRange(Int128 value, in NumProfile receiver)
    {
        int bits = 8 * receiver.StorageLength;
        if (bits >= 128) return true;
        Int128 modulus = (Int128)1 << bits;
        if (!receiver.Signed)
            return DecUnscaled.UAbs(value) < (UInt128)modulus;
        Int128 half = modulus >> 1;
        return value >= -half && value < half;
    }

    /// <summary>The unsigned BinaryCapacity receiver's stored value for an in-range input: the magnitude
    /// (§2023:14.9.25.4 GR6d.2.b) as the container's bits in the <see cref="Int128"/> carrier. A magnitude of 2^127
    /// (only <see cref="Int128.MinValue"/> has it) is its own bit pattern, which the 16-byte tier's
    /// <c>unchecked((UInt128))</c> store reinterprets exactly; every narrower container's
    /// magnitude is below 2^120 and converts unchanged.</summary>
    private static Int128 BinaryMagnitude(Int128 value) => unchecked((Int128)DecUnscaled.UAbs(value));
}
