// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The value-level numeric engine for WiseOwl COBOL, operating entirely on hardware-native <see cref="long"/>.
/// </summary>
/// <remarks>
/// <para>A COBOL fixed-point datum is represented as a native integer holding its <b>unscaled</b> value (every
/// digit, with the decimal point implied by a compile-time scale) — exactly the COBOL definition of fixed-point.
/// So all arithmetic is native integer math; nothing on an arithmetic path uses the software <c>decimal</c> or
/// <c>BigInteger</c> types (the two cold exceptions are BASECONVERT's digit accumulation and the exact expansion of
/// a binary64 PAST the Int128 carrier in a truncating landing — <c>CobolFloat.LowOrderDigits</c>).
/// (Pictures wider than 18 digits — COBOL-2002+ allows 31–38 — use a fixed-size <c>Int128</c> value-type escape
/// hatch (far cheaper than <c>BigInteger</c>), added when a program needs it; <c>COMP-1</c>/<c>COMP-2</c> are
/// <c>float</c>/<c>double</c> and bypass this engine.)</para>
/// <para>COBOL arithmetic operates on the algebraic VALUE of operands regardless of representation (ISO §2023:8.8.1):
/// the compiler aligns operand scales, does the native integer op, and hands the result here with the receiver's
/// <see cref="NumProfile"/>; this rescales to the receiver's scale (rounding by one of the eight modes), truncates
/// any high-order digits beyond the picture, and applies the unsigned-magnitude rule. Representation (DISPLAY /
/// COMP / COMP-3 / COMP-5) changes only the capacity discipline and the external byte image — not the value.</para>
/// </remarks>
[GeneratedCodeCallable]
public static partial class CobolNum
{
    /// <summary>
    /// Rescale an unscaled integer from <paramref name="fromScale"/> to <paramref name="toScale"/> fractional
    /// digits: widening multiplies by a power of ten (exact); narrowing divides, rounding with <paramref name="mode"/>.
    /// </summary>
    public static Int128 Rescale(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (toScale == fromScale) return value;
        if (toScale < fromScale) return Narrowed(value, fromScale - toScale, mode);
        int up = toScale - fromScale;
        for (; up > MaxPlaces; up -= MaxPlaces) value *= Pow10Wide(MaxPlaces);   // the carrier's own residue, one table power at a time
        return value * Pow10Wide(up);
    }

    /// <summary>The widest power of ten the <see cref="Int128"/> carrier holds, and so the widest rescaling one table power makes.</summary>
    private const int MaxPlaces = 38;

    /// <summary>⛔ A VALUE WITH ITS LOW-ORDER <paramref name="places"/> DIGITS DROPPED, rounded with <paramref name="mode"/>: the ONE narrowing of the signed and the
    /// unsigned carrier. A PICTURE P scaled receiver stands to the left of the decimal point (<c>PIC 9P(20)</c>'s scale is −20) and a value may have 38 fraction digits, so more
    /// digits may be dropped than the carrier has. Any carrier value is then below half a unit of the last place kept, and one tenth of a unit
    /// with its sign rounds as it does in every mode.</summary>
    private static T Narrowed<T>(T value, int places, CobolRounding mode) where T : System.Numerics.INumber<T> =>
        places <= MaxPlaces ? RoundDiv(value, T.CreateChecked(Pow10Wide(places)), mode)
            : RoundDiv(value == T.Zero ? T.Zero : value < T.Zero ? T.Zero - T.One : T.One, T.CreateChecked(10), mode);

    /// <summary>Whether the EXACT widening <paramref name="value"/> × 10^<paramref name="up"/> is representable
    /// in the Int128 carrier — the ONE test the three widening siblings share
    /// (<see cref="RescaleEscape"/>, <see cref="RescaleChecked"/>, <see cref="TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/>).
    /// <para>⛔ : it is also the test that decides whether a CHECKED store may look at the aligned
    /// value at all. <see cref="Rescale"/>'s widening multiply wraps in the carrier, and a wrap can land back
    /// INSIDE the receiver's capacity — <c>COMPUTE WC = 340282366920938463463374607432 ON SIZE ERROR</c> into
    /// <c>PIC S9(9)V9(9)</c> (a legal 30-digit literal, §2023:8.3.3.3.2) wrapped to 0.231788544, passed the capacity
    /// check, ran NOT ON SIZE ERROR and overwrote the receiver where §2023:14.7.5 storing rule 2 requires it
    /// unchanged. The size error condition is a fact about the ALGEBRAIC result ("further from zero than
    /// permitted for the associated resultant data item", §2023:14.7.5 case 3), never about a wrapped carrier.</para>
    /// <para>Returning false is a size error for every receiver whose capacity the carrier can express: the
    /// widest decimal capacity is 10^38 − 1 and every binary container up to a SIGNED 16-byte one is inside
    /// <see cref="Int128"/>, so a value the carrier cannot form at <paramref name="up"/> exceeds them all.
    /// (The same argument <c>CobolDec.ToUnscaledChecked</c> makes for the SDIDI lane.) The one
    /// container reaching past the carrier is an UNSIGNED 16-byte <c>COMP-5</c>, whose top half lies above the
    /// documented native intermediate (<c>CONFORMANCE.md</c> DOC-A.1-123: a scaled <see cref="Int128"/>,
    /// magnitude bound ≈ 1.7 × 10^38). An alignment landing there is the §2023:14.7.5 case-5 INTERMEDIATE range
    /// condition that item 179 (1) already documents as CHECKED, so false is the right answer there too — and
    /// it is the answer <see cref="RescaleEscape"/> gives on the value-semantics side. What it must never be is
    /// a wrap, which would keep |value − 2^128| silently.</para>
    /// <para>MinValue-safe by construction: the bound is written on the SIGNED value, never through
    /// <c>Int128.Abs</c>, which throws on <see cref="Int128.MinValue"/>.</para></summary>
    internal static bool WideningFits(Int128 value, int up)
    {
        if (up <= 0 || value == 0) return true;
        if (up > 38) return false;                       // 10^39 is past the carrier for every nonzero value
        Int128 f = Pow10Wide(up);                        // f ≥ 10, so both quotients are representable
        return value <= Int128.MaxValue / f && value >= Int128.MinValue / f;
    }

    /// <summary>The size-error-CHECKED sibling of <see cref="Rescale"/> for a numeric-EDITED receiver's final
    /// transfer: under <see cref="CobolRounding.Prohibited"/> an inexact narrowing throws
    /// <see cref="CobolSizeError"/> (ISO §2023:14.7.4.3 GR7), and a WIDENING the carrier cannot form throws the
    /// §2023:14.7.5 case-3 size error ("if, after radix point alignment and any applicable rounding specifications,
    /// the result of an arithmetic statement is further from zero than permitted for the associated resultant
    /// data item") — the caller's ON SIZE ERROR / EC-SIZE machinery catches either and leaves the receiver
    /// UNCHANGED. Mirror of the numeric path's <see cref="TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/>
    /// and the standard-decimal <c>CobolDec.ToUnscaledChecked</c>, so all three receiver categories agree.
    /// Every other mode rescales normally (a rounding mode is never a size error by rescale).
    /// <para>⛔ : the widening arm was the plain <see cref="Rescale"/>, so the alignment wrapped and
    /// <c>CobolEdit.TryFormat</c> then capacity-checked the WRAPPED value — a no-op guard on exactly the
    /// magnitudes it exists to catch.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 RescaleChecked(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (!WideningFits(value, toScale - fromScale))
            throw CobolSizeError.AlignmentTruncation(toScale, mode);
        return Rescale(value, fromScale, toScale, mode);
    }

    /// <summary>
    /// Store an arithmetic result (the unscaled integer <paramref name="value"/> at <paramref name="valueScale"/>)
    /// into the receiver: rescale to the receiver's scale (rounding with <paramref name="mode"/>), drop any
    /// high-order digits beyond the picture (the no-ON-SIZE-ERROR behavior), and apply the unsigned-magnitude rule
    /// for an unsigned receiver (ISO §2023:14.9.25.4 GR6d.2.b). Returns the receiver's stored unscaled integer.
    /// <para>This IS the determination <c>CONFORMANCE.md</c> DOC-A.1-70 documents for a §2023:14.7.5 case-3 size error
    /// with no SIZE ERROR phrase and EC-SIZE checking off (§2023:14.7.5 no-phrase rule 4 names the condition;
    /// §2023:14.6.13.1.3 GR8 hands the disposition to the implementor): "execution continues and the resultant
    /// identifier receives the LOW-ORDER digits of the result aligned at its scale". It is the same rule for a
    /// MOVE, whose §2023:14.6.8.2 GR4 alignment is "transferred to the receiving digits with zero fill or truncation on
    /// either end".</para>
    /// <para>⛔  — WHY THE WIDENING IS SPLIT BY CAPACITY DISCIPLINE. "Low-order digits" is a DECIMAL
    /// statement for a DISPLAY/COMP/PACKED receiver and the container's two's-complement residue for a
    /// BinaryCapacity one; neither is "the Int128 carrier's binary wrap, then a decimal mod". Aligning through the
    /// plain <see cref="Rescale"/> and only THEN taking the decimal mod composed the two:
    /// <c>COMPUTE WC = 1000000000000000000000000000000</c> into <c>PIC S9(9)V9(9)</c> stored
    /// −123822295.304634368 — the low digits of 10^39 wrapped modulo 2^128 — where the result's low-order 18
    /// digits are all zero. <see cref="RescaleStoreCap"/> drops the digits a ≤38-digit store could never use
    /// BEFORE the multiply, so the composition is exact: 10^D divides 10^38 for every D ≤ 38, hence
    /// (v·10^s mod 10^38) mod 10^D = v·10^s mod 10^D. The BinaryCapacity arm keeps <see cref="Rescale"/>, whose
    /// carrier wrap IS modulo 2^128 and therefore already exact modulo the container's 2^bits.
    /// (<see cref="StoreU"/> has had this split — its cap argument — since R10; this was the unfixed arm.)</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static Int128 Store(Int128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStore(value, valueScale, receiver, mode, out Int128 exact), exact);
        // Native two's-complement width (COMP-5 / BINARY-CHAR family): 2^bits divides the carrier's own 2^128 wrap, so
        // the plain alignment's residue is exact without a decimal cap.
        Int128 aligned = receiver.Truncation == NumericTruncation.BinaryCapacity
            ? Rescale(value, valueScale, receiver.FractionScale, mode)
            : RescaleStoreCap(value, valueScale, receiver.FractionScale, mode);
        return Commit(aligned, receiver);
    }

    /// <summary>⛔ THE UNCHECKED STORE UNDER ROUNDED MODE IS PROHIBITED: the checked store's answer, or the raise of §2023:14.7.4.3 GR7. "Cannot be represented
    /// exactly in the resultant identifier" is asked of the whole value, so one with more integer digits than the receiver (12345 into PIC 9(3)) is refused as one with
    /// more fraction digits is, and no digit of it is stored whether or not checking is enabled (docs/conformance DOC-A.1-70). The statement's keep
    /// (<c>SizeErrorScope.KeepsOnProhibitedInexact</c>) takes the raise, and the resultant is unchanged.</summary>
    private static Int128 ExactOnly(bool represented, Int128 stored) => represented ? stored : throw CobolSizeError.ProhibitedInexact();

    /// <summary>
    /// Store an arithmetic result with SIZE ERROR checking (ISO §2023:14.7.5 phase-b): rescale to the receiver scale
    /// (rounding with <paramref name="mode"/>) and bounds-check against the picture before committing. Returns
    /// <c>false</c> — leaving <paramref name="stored"/> meaningless and the receiver to be left unchanged by the
    /// caller — when (a) the rescaled value's magnitude exceeds the receiver's digit capacity (high-order overflow,
    /// §2023:14.7.5 case 3), or (b) <paramref name="mode"/> is <see cref="CobolRounding.Prohibited"/> and the rescale is
    /// inexact (a nonzero fraction would be dropped, §2023:14.7.4.3 GR7). Otherwise stores the value (unsigned-magnitude
    /// rule applied, §2023:14.9.25.4 GR6d.2.b) and returns <c>true</c>. This is the checked sibling of <see cref="Store"/>, used
    /// only when an ON SIZE ERROR phrase is present.
    /// <para>⛔ : the capacity check must never look at a WRAPPED alignment. The widening multiply
    /// in <see cref="Rescale"/> wraps in the carrier, and a wrap can land back inside the receiver's capacity, so
    /// the guard silently passed exactly the magnitudes it exists to catch — see <see cref="WideningFits"/>,
    /// which is now consulted first.</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static bool TryStore(Int128 value, int valueScale, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        // PROHIBITED: an inexact rescale is a size error regardless of capacity (§2023:14.7.4.3 GR7) — receiver unchanged.
        if (mode == CobolRounding.Prohibited && IsInexactAtScale(value, valueScale, receiver.FractionScale))
            return false;

        // §2023:14.7.5 case 3 on the ALIGNMENT itself: a widening the Int128 carrier cannot form is further from zero
        // than ANY fixed-point receiver permits — storing rule 2 leaves the receiver unchanged.
        if (!WideningFits(value, receiver.FractionScale - valueScale)) return false;

        return TryCommit(Rescale(value, valueScale, receiver.FractionScale, mode), receiver, out stored);
    }

    /// <summary>Store a STANDARD-DECIMAL intermediate (§2023:8.8.1.5) into the receiver: the §2023:14.7 final transfer —
    /// the SDIDI rescales to the receiver's scale with the statement's ROUNDED <paramref name="mode"/>, then the
    /// normal capacity rules apply.</summary>
    [GeneratedCodeCallable]
    public static Int128 Store(CobolDec value, in NumProfile receiver, CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStore(value, receiver, mode, out Int128 exact), exact);
        // The UNSIGNED 16-BYTE container: its magnitude range [0, 2^128) is past the Int128 landing.
        if (HoldsPastInt128(receiver))
            return unchecked((Int128)value.ToUnscaledMagnitude(receiver.FractionScale, mode, checkedTransfer: false));
        return Commit(receiver.Truncation == NumericTruncation.BinaryCapacity
            ? value.ToUnscaledBits(receiver.FractionScale, mode, 8 * receiver.StorageLength) : value.ToUnscaled(receiver.FractionScale, mode), receiver);
    }

    /// <summary>Does this receiver's container hold a value past <see cref="Int128.MaxValue"/> — an UNSIGNED 16-byte
    /// radix-2 item of the BinaryCapacity discipline (<see cref="NumProfile.ImageExceedsInt128"/>; DOC-A.1-208 gives
    /// the item its full container, kb/Work R10)? The ONE test the SDIDI landings ask for their unsigned arm.</summary>
    private static bool HoldsPastInt128(in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity && receiver.ImageExceedsInt128;

    /// <summary>The SIZE-ERROR-checked sibling of the SDIDI store: false on capacity overflow or a
    /// PROHIBITED-inexact transfer (receiver to be left unchanged by the caller).</summary>
    [GeneratedCodeCallable]
    public static bool TryStore(CobolDec value, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        if (HoldsPastInt128(receiver))
        {
            // The UNSIGNED 16-BYTE container: every magnitude below 2^128 is in its range (DOC-A.1-208),
            // so only the PROHIBITED-inexact transfer (§2023:14.7.4.3 GR7) and a value past every container fail.
            try { stored = unchecked((Int128)value.ToUnscaledMagnitude(receiver.FractionScale, mode, checkedTransfer: true)); }
            catch (CobolSizeError) { return false; }
            return true;
        }
        Int128 v;
        // The CHECKED transfer: a magnitude past the Int128 carrier is a size error here, never the
        // low-order digits the unchecked ToUnscaled keeps — those passed the capacity check below as 0 and stored,
        // so COMPUTE X5 = 10 ** 100 ON SIZE ERROR ran NOT ON SIZE ERROR under STANDARD-DECIMAL.
        try { v = value.ToUnscaledChecked(receiver.FractionScale, mode); }
        catch (CobolSizeError) { return false; }   // PROHIBITED-inexact transfer (§2023:14.7.4.3 GR7) or the §2023:14.7.5 case-3 overflow
        return TryCommit(v, receiver, out stored);
    }

    /// <summary>⛔ THE RAISING FINAL TRANSFER — the store for a receiver whose statement has EC-SIZE checking
    /// enabled but NO <c>ON SIZE ERROR</c> flag to latch, because the store is not inside an arithmetic
    /// statement at all. The two dispositions of a §2023:14.7.5 case-3 overflow are already written
    /// once each: <see cref="Store(Int128, int, in NumProfile, CobolRounding)"/> is the checking-OFF one
    /// (<c>CONFORMANCE.md</c> DOC-A.1-70 — the result's LOW-ORDER digits) and
    /// <see cref="TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/> is the phrase-driven one
    /// (false ⇒ the receiver is left unchanged). This is the THIRD caller shape, and it is an expression:
    /// §2023:14.7.5's no-phrase rule 4 — "if the result of the arithmetic statement is a value further from zero
    /// than permitted for the associated resultant data item, the EC-SIZE-TRUNCATION exception condition is set
    /// to exist" — with the disposition of §2023:14.6.13.1.3, which for this implementation is a
    /// <see cref="CobolSizeError"/> the enclosing statement's fatal-ambient guard dispatches
    /// (<c>EcEmitter.Gates</c>).
    /// <para>Its live callers are the ACTIVATING element's §2023:14.2.3 GR9/GR10 argument crossings — "if the formal
    /// parameter is numeric, a COMPUTE statement without the ROUNDED phrase" — on the CALL lane (through
    /// <c>CobolArgAdapt.LandForFormal</c>) and the INVOKE lane (<c>OoEmitter</c>'s BY CONTENT arms), which have
    /// no SIZE ERROR phrase to offer and no arithmetic statement to hang one on. Every such crossing is
    /// compiled as this store when EC-SIZE-TRUNCATION checking is enabled at the activating statement and as
    /// the plain <see cref="Store(Int128, int, in NumProfile, CobolRounding)"/> when it is not — the same
    /// compile-time kernel selection the arithmetic store makes.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 StoreOrRaise(Int128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStore(value, valueScale, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The unsigned-wide lane of <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>
    /// (kb/Work R10's container-bits contract — named, never overloaded, because an int constant converts
    /// implicitly to both wide types).</summary>
    [GeneratedCodeCallable]
    public static Int128 StoreUOrRaise(UInt128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStoreU(value, valueScale, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The STANDARD-DECIMAL lane of <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>
    /// — the §2023:14.7 final transfer of an SDIDI intermediate (§2023:8.8.1.5).</summary>
    [GeneratedCodeCallable]
    public static Int128 StoreOrRaise(CobolDec value, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation) =>
        TryStore(value, receiver, mode, out Int128 stored) ? stored : throw SizeTruncation(receiver);

    /// <summary>The one message for every <see cref="StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/>
    /// lane (ISO §2023:14.7.5 case 3 + no-phrase rule 4).</summary>
    private static CobolSizeError SizeTruncation(in NumProfile receiver) =>
        CobolSizeError.Truncation($"the value is further from zero than the {receiver.Digits}-digit receiving item permits "
            + "(ISO §2023:14.7.5 GR3 — EC-SIZE-TRUNCATION)");

    // ── ⛔ THE RECEIVER'S CAPACITY DISCIPLINE: ONE truncating commit and ONE checked commit over a value
    // already ALIGNED at the receiver's scale. The capacity of a receiver is a property of its NumProfile, never of the
    // carrier the result arrived on: every Store / TryStore / StoreOrRaise lane (Int128, the SDIDI's CobolDec, the
    // unsigned-wide UInt128) does only its own alignment and ends here, and the class test's range half
    // (CobolNum.Image's IsNumericImage, its binary and packed arms) asks the same Fits. Before it the discipline was written once per lane and a
    // fourth time for the class test, and the R10/F74 shift-mask bug had to be found and fixed in each copy. ──────────

    /// <summary>Whether a value ALIGNED at the receiver's scale is within the receiver's capacity — the §2023:14.7.5 GR3
    /// test ("further from zero than permitted for the associated resultant data item"). A BinaryCapacity receiver
    /// (COMP-5 / the BINARY-CHAR family) is bounded by the native two's-complement range of its byte width
    /// (§2023:13.18.60.4 GR12 / DOC-A.1-208, <see cref="InBinaryRange"/>); every other by its digit count, 10^Digits.
    /// MinValue-safe: the digit bound is taken on <see cref="DecUnscaled.UAbs"/>, never <c>Int128.Abs</c>.</summary>
    private static bool Fits(Int128 aligned, in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity
            ? InBinaryRange(aligned, receiver)
            : DecUnscaled.UAbs(aligned) < (UInt128)Pow10Wide(receiver.Digits);

    /// <summary>The truncating commit — the no-ON-SIZE-ERROR disposition (<c>CONFORMANCE.md</c> DOC-A.1-70: the
    /// LOW-ORDER digits): a BinaryCapacity receiver keeps the container's residue (<see cref="WrapBinary"/>), every other
    /// the value modulo 10^Digits; an unsigned receiver then stores the magnitude (§2023:14.9.25.4 GR6d.2.b).</summary>
    private static Int128 Commit(Int128 aligned, in NumProfile receiver) =>
        receiver.Truncation == NumericTruncation.BinaryCapacity
            ? WrapBinary(aligned, receiver)
            : StoredSign(aligned % Pow10Wide(receiver.Digits), receiver);

    /// <summary>The checked commit — the ON SIZE ERROR disposition (§2023:14.7.5 storing rule 2, the receiver unchanged): false when the value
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
    /// reduced to what the receiver keeps first — a 16-byte container keeps it whole as its two's-complement BITS (kb/Work
    /// R10), a narrower container its residue modulo 2^bits, a digit-count receiver its low-order 38 digits (10^Digits
    /// divides 10^38).</summary>
    private static Int128 CommitU(UInt128 aligned, in NumProfile receiver)
    {
        if (aligned > (UInt128)Int128.MaxValue)
        {
            bool binary = receiver.Truncation == NumericTruncation.BinaryCapacity;
            if (binary && 8 * receiver.StorageLength >= 128) return unchecked((Int128)aligned);
            aligned %= binary ? BinaryModulusU(8 * receiver.StorageLength) : Pow10U(38);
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
    /// storage width — the deterministic no-ON-SIZE-ERROR truncation for COMP-5 / the BINARY-CHAR family (the
    /// width analog of the DigitCount path's <c>%= 10^Digits</c>). A signed receiver folds by modulo 2^bits into
    /// [-2^(bits-1), 2^(bits-1)) (exactly a native sbyte/short/int/long cast); an unsigned receiver stores the
    /// magnitude (ISO §2023:14.9.25.4 GR6d.2.b) reduced modulo 2^bits into [0, 2^bits). §2023:13.18.60.4 GR12/GR21 / DOC-A.1-208.
    /// <para>⛔ THE 16-BYTE TIER RETURNS CONTAINER BITS (kb/Work R10, F74). A C# <c>Int128</c> shift count is
    /// masked to 7 bits, so the old <c>1 &lt;&lt; 128</c> silently produced modulus 1 and every 16-byte store
    /// collapsed to 0. At bits = 128 the container range equals (unsigned: doubles) the <c>Int128</c> domain, so
    /// the residue is returned as the container's TWO'S-COMPLEMENT BITS: an unsigned 16-byte receiver's stored
    /// value in [2^127, 2^128) lands with its high bit in the sign position, and the emitted store's
    /// <c>unchecked((UInt128))</c> cast reinterprets it exactly. The magnitude of <c>Int128.MinValue</c> (2^127,
    /// which <c>Int128.Abs</c> cannot represent) is exactly its own bit pattern.</para></summary>
    private static Int128 WrapBinary(Int128 value, in NumProfile receiver)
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
    /// width — the SIZE ERROR test for COMP-5 / the BINARY-CHAR family: signed [-2^(bits-1), 2^(bits-1));
    /// unsigned magnitude [0, 2^bits) (§2023:13.18.60.4 GR12 / DOC-A.1-208; §2023:14.9.25.4 GR6d.2.b for the unsigned-magnitude rule).
    /// At bits = 128 every <c>Int128</c> value is in range — signed because the domains coincide, unsigned
    /// because every magnitude ≤ 2^127 &lt; 2^128 (kb/Work R10, F74 — the shift-mask bug made this leg answer
    /// "[0, 1)" and the signed leg answer "never", so SIZE ERROR fired on every in-range 16-byte store).</summary>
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
    /// <c>unchecked((UInt128))</c> store reinterprets exactly (kb/Work R10); every narrower container's
    /// magnitude is below 2^120 and converts unchanged.</summary>
    private static Int128 BinaryMagnitude(Int128 value) => unchecked((Int128)DecUnscaled.UAbs(value));

    // ── The UNSIGNED WIDE lane (owner decision: unsigned COMP-5 carriers are
    // ulong / UInt128, and the item owns its full container range, DOC-A.1-208). A value in
    // (Int128.MaxValue, 2^128) exists ONLY in a 16-byte unsigned BinaryCapacity item; it enters generated code
    // as a UInt128-typed expression (the item's field read, or the HIGHEST-ALGEBRAIC fold literal §2023:15.43.4 RV2),
    // and the EMITTER routes it here by the operand's static carrier (NumX.U) — the U-suffixed names are
    // deliberate, see FormatDisplayU's remark on the int-constant CS0121 ambiguity an overload pair causes.
    // The VALUE-preserving paths (store, display, compare) take the full range; the ARITHMETIC engine's
    // intermediate stays Int128 (documented, CONFORMANCE.md DOC-A.1-123), so an operand beyond it goes through
    // Widen, which raises the size-error condition rather than wrapping. ─────────────────────────────────────────

    /// <summary>Narrow an unsigned wide value into the native arithmetic intermediate (<see cref="Int128"/> —
    /// the documented §2023:8.8.1.3 native technique). A value beyond <see cref="Int128.MaxValue"/> cannot enter the
    /// intermediate: it raises the size-error condition (EC-SIZE-OVERFLOW; ON SIZE ERROR catches it, without the
    /// phrase it surfaces loud) — never a silent two's-complement wrap to a negative operand.</summary>
    [GeneratedCodeCallable]
    public static Int128 Widen(UInt128 value) =>
        value <= (UInt128)Int128.MaxValue
            ? (Int128)value
            : throw CobolSizeError.Overflow("operand " + value + " exceeds the native arithmetic intermediate range "
                + "(Int128 — the documented native technique, ISO §2023:8.8.1.3 / CONFORMANCE.md DOC-A.1-123)");

    /// <summary>Store an unsigned wide value (a 16-byte unsigned COMP-5 item's full-container value, or the
    /// HIGHEST-ALGEBRAIC fold of one — §2023:15.43.4 RV2) into the receiver: rescale to the receiver's scale, then the
    /// receiver's capacity discipline. The unsigned-magnitude rule (§2023:14.9.25.4 GR6d.2.b) is a no-op — the sending
    /// value is non-negative. Returns the stored unscaled integer; ⛔ for a 16-byte BinaryCapacity receiver the
    /// return is the container's two's-complement BITS (see <see cref="WrapBinary"/>) — the emitted
    /// <c>unchecked((UInt128))</c> store cast reinterprets exactly.</summary>
    [GeneratedCodeCallable]
    public static Int128 StoreU(UInt128 value, int valueScale, in NumProfile receiver,
        CobolRounding mode = CobolRounding.Truncation)
    {
        if (mode == CobolRounding.Prohibited) return ExactOnly(TryStoreU(value, valueScale, receiver, mode, out Int128 exact), exact);
        UInt128 capacity = receiver.Truncation == NumericTruncation.BinaryCapacity
            ? BinaryModulusU(8 * receiver.StorageLength) : Pow10U(receiver.Digits);
        return CommitU(RescaleU(value, valueScale, receiver.FractionScale, mode, capacity), receiver);
    }

    /// <summary>The SIZE-ERROR-checked sibling of <see cref="StoreU"/>: false on capacity overflow or a
    /// PROHIBITED-inexact transfer (receiver left unchanged by the caller).</summary>
    [GeneratedCodeCallable]
    public static bool TryStoreU(UInt128 value, int valueScale, in NumProfile receiver, CobolRounding mode, out Int128 stored)
    {
        stored = 0;
        if (mode == CobolRounding.Prohibited && IsInexactAtScale(value, valueScale, receiver.FractionScale))
            return false;   // inexact narrowing under PROHIBITED (§2023:14.7.4.3 GR7)
        // Align exactly for the range check: a WIDENING beyond UInt128 already exceeds every capacity below it.
        int up = receiver.FractionScale - valueScale;
        if (!WideningFitsU(value, up)) return false;
        UInt128 v = up > 0 ? value * Pow10U(up)
                  : up < 0 ? Narrowed(value, -up, mode)
                  : value;
        return TryCommitU(v, receiver, out stored);
    }

    /// <summary>The unsigned-wide twin of <see cref="WideningFits"/>: whether <paramref name="value"/> × 10^<paramref name="up"/>
    /// is representable in <see cref="UInt128"/> — the one test <see cref="TryStoreU"/>, <see cref="RescaleCheckedU"/> and
    /// <see cref="RescaleU"/> share.</summary>
    private static bool WideningFitsU(UInt128 value, int up) =>
        up <= 0 || value == 0 || (up <= 38 && value <= UInt128.MaxValue / Pow10U(up));

    /// <summary>2^bits as a <see cref="UInt128"/> capacity modulus, with <c>0</c> encoding the full 2^128 (which
    /// <see cref="UInt128"/> cannot represent; a C# shift count is masked, so <c>1 &lt;&lt; 128</c> would silently
    /// be 1 — the F74 bug shape this helper exists to fence off).</summary>
    private static UInt128 BinaryModulusU(int bits) => bits >= 128 ? 0 : (UInt128)1 << bits;

    /// <summary>Compare two Int128-lane operands by algebraic VALUE at their own scales (ISO §2023:8.8.4.2.4) —
    /// sign split, then the magnitude compare rides the unsigned overload's non-widening alignment trick.
    /// ⛔ THE REASON THIS EXISTS: aligning both sides to the common scale first widens with an
    /// UNCHECKED multiply, and at (max integer digits) + (max fraction digits) &gt; 38 the widened operand wrapped
    /// SILENTLY — <c>IF BIGV &gt; SMLV</c> over a <c>PIC 9(24)</c> and a <c>PIC 9V9(15)</c>, two legal in-range
    /// items, evaluated FALSE. A comparison has a defined answer for every pair of legal operands, so it must
    /// never widen at all.</summary>
    [GeneratedCodeCallable]
    public static int Compare(Int128 a, int aScale, Int128 b, int bScale)
    {
        if (a < 0 && b >= 0) return -1;
        if (a >= 0 && b < 0) return 1;
        int c = CompareU(a < 0 ? (UInt128)(-a) : (UInt128)a, aScale,
                         b < 0 ? (UInt128)(-b) : (UInt128)b, bScale);
        return a < 0 ? -c : c;
    }

    /// <summary>The <see cref="Rescale"/> sibling whose WIDENING is overflow-checked: a value that cannot be
    /// represented at <paramref name="toScale"/> inside the Int128 intermediate raises the size-error condition
    /// (EC-SIZE-OVERFLOW) instead of wrapping — the D1 escape-boundary policy (a 39-digit
    /// intermediate is not a computable value, and a silent wrap handed MIN a NEGATIVE result over two positive
    /// arguments). Narrowing rounds exactly as <see cref="Rescale"/> does. Value-semantics consumers (intrinsic
    /// argument alignment, subscripts, comparisons that still align) ride this; the arithmetic store path keeps
    /// <see cref="Rescale"/>'s documented wrap-without-phrase determination (CONFORMANCE.md §7 item 179).</summary>
    [GeneratedCodeCallable]
    public static Int128 RescaleEscape(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        // The bound is the shared WideningFits predicate — written on the SIGNED value rather
        // than through Int128.Abs, which throws on Int128.MinValue, a value the R10 bits contract can deliver
        // here. One rule, one place: this arm, RescaleChecked and TryStore all
        // ask the same question and differ only in what they do with the answer.
        if (!WideningFits(value, toScale - fromScale))
            throw CobolSizeError.Overflow($"scale alignment to {toScale} fraction digits exceeds the Int128 "
                + "intermediate (ISO §2023:8.8.1 alignment at the D1 escape boundary — EC-SIZE-OVERFLOW)");
        return Rescale(value, fromScale, toScale, mode);
    }

    /// <summary>The store-semantics widening sibling of <see cref="RescaleEscape"/>: digits a ≤38-digit store
    /// could never use are dropped BEFORE the multiply (decimal high-order truncation — the same cap
    /// <c>CobolDec.ToUnscaled</c>'s widening arm applies), so a receiver-bound rescale composes with the
    /// store's own digit-capacity mod instead of wrapping in binary. Selection results landing in a KNOWN
    /// receiver ride this (a MOVE has §2023:14.9.25.4 GR6 truncation semantics, not raise semantics), as does the
    /// §2023:14.2.3 GR9/GR10 CALL-argument landing (<c>CobolArgAdapt.Land</c>); the receiverless
    /// lane stays loud on <see cref="RescaleEscape"/>.
    /// <para>The cap test is the <c>keep</c> power-of-ten compare, not a digit-count loop: with
    /// <c>keep = max(0, 38 − shift)</c>, "<c>mag</c> has more than <c>keep</c> digits" IS
    /// <c>mag &gt;= 10^keep</c>, so the test is a table lookup and a compare on what is now a PER-ACCESS ABI
    /// path (<c>CobolArgAdapt.Num</c>'s §2023:14.2.3 GR8 view re-lands on every reference to the formal).</para></summary>
    [GeneratedCodeCallable]
    public static Int128 RescaleStoreCap(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (toScale <= fromScale) return Rescale(value, fromScale, toScale, mode);
        if (mode == CobolRounding.Prohibited) return RescaleChecked(value, fromScale, toScale, mode);   // no low-order digits of a value rule 7 refuses
        int shift = toScale - fromScale;
        if (value == 0) return 0;
        bool neg = value < 0;
        // ⛔ The magnitude is Magnitude's (Int128.Abs THROWS on Int128.MinValue, which this path can be handed:
        // the R10 bits contract lets a 16-byte unsigned carrier's top-half value arrive as MinValue). A 39-digit
        // magnitude always takes the cap branch below anyway, so pre-reducing modulo 10^38 loses nothing the
        // result could have used and brings it back inside the carrier.
        Int128 mag = (Int128)(DecUnscaled.UAbs(value) % (UInt128)Pow10Wide(38));
        Int128 keep = Pow10Wide(Math.Max(0, 38 - shift));
        if (mag >= keep)
        {
            mag %= keep;
            if (mag == 0) return 0;
        }
        Int128 r = mag * Pow10Wide(shift);
        return neg ? -r : r;
    }

    /// <summary>The unsigned-wide lane of <see cref="RescaleStoreCap"/> (kb/Work R10's <see cref="UInt128"/>
    /// carrier — a 16-byte unsigned COMP-5 item's full container value): the value rescaled to
    /// <paramref name="toScale"/> with <paramref name="mode"/>, keeping the LOW-ORDER 38 digits as an
    /// <see cref="Int128"/> — every digit a numeric-edited receiver (at most 31 digit positions) can show, so the
    /// edit's own high-order truncation then applies exactly as it does to the native lane (the no-phrase store's
    /// DOC-A.1-70 disposition, and a MOVE's §2023:14.6.8 truncation). The value is never routed through
    /// <see cref="Widen"/>: a store carries the item's full container range, as <see cref="StoreU"/> does.
    /// A narrowing rounds the WHOLE value first (the discarded digits decide the rounding); a widening reduces it to
    /// its low-order 38 digits, which fit the <see cref="Int128"/>, and hands it to <see cref="RescaleStoreCap"/>'s
    /// decimal high-order truncation. (Not <see cref="RescaleU"/>: its decade loop needs capacity × 10 ≤ 2^128, and
    /// 10^39 is past it.) ⛔ Distinctly named, never an overload (see <see cref="StoreUOrRaise"/>).</summary>
    [GeneratedCodeCallable]
    public static Int128 RescaleStoreCapU(UInt128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (mode == CobolRounding.Prohibited) return RescaleCheckedU(value, fromScale, toScale, mode);   // no low-order digits of a value rule 7 refuses
        UInt128 cap = Pow10U(38);
        return toScale < fromScale
            ? (Int128)(Narrowed(value, fromScale - toScale, mode) % cap)
            : RescaleStoreCap((Int128)(value % cap), fromScale, toScale, mode);
    }

    /// <summary>The size-error-CHECKED unsigned-wide lane of <see cref="RescaleChecked"/>, for the same edited
    /// final transfer under ON SIZE ERROR / EC-SIZE checking: a PROHIBITED-inexact narrowing (ISO §2023:14.7.4.3 GR7) or a
    /// value whose alignment is past the <see cref="Int128"/> the edit takes, and so past every numeric-edited
    /// receiver's digit capacity (§2023:14.7.5 case 3), throws the EC-SIZE-TRUNCATION <see cref="CobolSizeError"/> that the
    /// statement's machinery catches, leaving the receiver unchanged; an in-range value returns exact, and the
    /// edit's TryFormat then makes the receiver's own capacity test.
    /// ⛔ Distinctly named, never an overload (see <see cref="StoreUOrRaise"/>).</summary>
    [GeneratedCodeCallable]
    public static Int128 RescaleCheckedU(UInt128 value, int fromScale, int toScale, CobolRounding mode)
    {
        int up = toScale - fromScale;
        UInt128 v = !WideningFitsU(value, up) ? UInt128.MaxValue
            : up > 0 ? value * Pow10U(up)
            : up < 0 ? Narrowed(value, -up, mode)
            : value;
        if (v > (UInt128)Int128.MaxValue)
            throw CobolSizeError.AlignmentTruncation(toScale, mode);
        return (Int128)v;
    }

    /// <summary>Compare an unsigned wide operand against an Int128-lane operand by algebraic VALUE at their own
    /// scales (ISO §2023:8.8.4.2.4). Returns &lt;0 / 0 / &gt;0. A negative right side is always the lesser; the
    /// non-negative compare rides the both-unsigned overload.</summary>
    [GeneratedCodeCallable]
    public static int CompareU(UInt128 a, int aScale, Int128 b, int bScale) =>
        b < 0 ? 1 : CompareU(a, aScale, (UInt128)b, bScale);

    /// <summary>The mirrored operand order (an Int128-lane left side against an unsigned wide right side).</summary>
    [GeneratedCodeCallable]
    public static int CompareU(Int128 a, int aScale, UInt128 b, int bScale) => -CompareU(b, bScale, a, aScale);

    /// <summary>Both sides unsigned wide: align the smaller-scale side up by a power of ten and compare. When the
    /// scale-up would overflow <see cref="UInt128"/>, that side's algebraic value strictly exceeds the other
    /// (which fits) — no wider intermediate is needed.</summary>
    [GeneratedCodeCallable]
    public static int CompareU(UInt128 a, int aScale, UInt128 b, int bScale)
    {
        if (aScale == bScale) return a.CompareTo(b);
        if (aScale < bScale)
        {
            UInt128 f = Pow10U(bScale - aScale);
            if (a != 0 && a > UInt128.MaxValue / f) return 1;   // a's value overflows the alignment ⇒ a > b
            return (a * f).CompareTo(b);
        }
        return -CompareU(b, bScale, a, aScale);
    }

    /// <summary>The DISPLAY image of an unsigned wide item's value — the unsigned-wide sibling of
    /// <see cref="FormatDisplay(Int128, in NumProfile)"/> (a 16-byte unsigned COMP-5 item is always unsigned, so
    /// the image is the bare magnitude run at the picture's digit count). ⚠ The digit count is the PICTURE's even
    /// for a BinaryCapacity item holding a beyond-PICTURE value — a DETERMINATION, not an oversight: ISO §2023:14.9.11.4
    /// GR1 leaves "any conversion of data required between … identifier-1 and the device" to the implementor, the
    /// vendors split (IBM prints the container value, GnuCOBOL the PICTURE-digit image), and the owner chose
    /// GnuCOBOL (kb/Work R13; docs/CONFORMANCE.md DOC-A.1-56; golden <c>comp5_display_beyond_picture</c>).
    /// ⛔ DISTINCTLY NAMED, not an overload:
    /// an <c>int</c> constant converts implicitly to BOTH <see cref="Int128"/> and <see cref="UInt128"/>
    /// (the constant-expression conversion chains through <c>uint</c>), so a same-name overload pair makes
    /// every emitted <c>Store(0, …)</c>-shaped call a CS0121 ambiguity — 119 corpus programs failed exactly
    /// that way. The emitter picks the U-named lane from the operand's static carrier (NumX.U).</summary>
    [GeneratedCodeCallable]
    public static string FormatDisplayU(UInt128 value, in NumProfile receiver) =>
        FormatUnsignedDisplayU(value, receiver.Digits);

    /// <summary>The unsigned-wide sibling of <see cref="FormatUnsignedDisplay(Int128, int)"/> (distinctly
    /// named — see <see cref="FormatDisplayU"/>).</summary>
    [GeneratedCodeCallable]
    public static string FormatUnsignedDisplayU(UInt128 value, int digits) =>
        digits <= 0 ? "" : string.Create(digits, value % Pow10U(digits), static (image, m) => WriteDigits(image, m));

    /// <summary>Rescale an unsigned wide unscaled value between fraction scales. Narrowing divides with the
    /// rounding <paramref name="mode"/> (the shared generic <see cref="RoundDiv{T}"/> kernel). Widening multiplies
    /// by 10^k; a product beyond <see cref="UInt128"/> reduces MODULO the receiver's capacity
    /// (<paramref name="capacityModulus"/>) one decade at a time — the deterministic no-ON-SIZE-ERROR truncation,
    /// identical in effect to the in-range path followed by the caller's capacity reduction.</summary>
    private static UInt128 RescaleU(UInt128 value, int fromScale, int toScale, CobolRounding mode, UInt128 capacityModulus)
    {
        if (toScale == fromScale || value == 0) return value;
        if (toScale < fromScale) return Narrowed(value, fromScale - toScale, mode);
        int k = toScale - fromScale;
        if (WideningFitsU(value, k)) return value * Pow10U(k);
        // The exact product exceeds UInt128 — reduce modulo the receiver's capacity one decade at a time (each
        // step's operand stays below capacity × 10 ≤ 2^128); modulus 2^128 arrives encoded as 0, where the
        // unchecked multiply IS the reduction.
        UInt128 r = capacityModulus == 0 ? value : value % capacityModulus;
        for (int i = 0; i < k; i++)
            r = capacityModulus == 0 ? unchecked(r * 10) : (r * 10) % capacityModulus;
        return r;
    }

    /// <summary>10^n as a <see cref="UInt128"/> (n in 0..38 — every capacity bound below 2^128).</summary>
    private static UInt128 Pow10U(int n) => (UInt128)Pow10Wide(n);

    /// <summary>True when rescaling <paramref name="value"/> from <paramref name="fromScale"/> to a smaller
    /// <paramref name="toScale"/> would drop a nonzero fraction (an inexact transfer).</summary>
    private static bool IsInexactAtScale(Int128 value, int fromScale, int toScale) =>
        toScale < fromScale && (fromScale - toScale > MaxPlaces ? value != 0 : value % Pow10Wide(fromScale - toScale) != 0);

    /// <inheritdoc cref="IsInexactAtScale(Int128, int, int)"/>
    private static bool IsInexactAtScale(UInt128 value, int fromScale, int toScale) =>
        toScale < fromScale && (fromScale - toScale > MaxPlaces ? value != 0 : value % Pow10U(fromScale - toScale) != 0);

    // ── The ORDINAL-POSITION integrality rule (ISO §2023:8.4.2.3.4 GR1b · §2023:8.4.3.3.4 GR5)c)) ──────
    // A subscript and a reference-modifier leftmost-position/length are the VALUE of an arithmetic expression, and
    // BOTH clauses make a non-integer value an exception condition rather than a truncation. A WiseOwl COBOL numeric
    // item stores UNSCALED (PIC 9V9 VALUE 2.0 is the field 20L, scale 1), so the value question and the storage
    // question are different questions — reading the storage as an occurrence number is how a store would index
    // occurrence 20 for the subscript 2.0. These two helpers are the ONE place that difference is resolved; the
    // two positions differ ONLY in which Table 13 condition they name (EC-BOUND-SUBSCRIPT vs EC-BOUND-REF-MOD),
    // which is why the wrappers live with their position (CobolPosition<PositionUse.Subscript>.Read / CobolPosition<PositionUse.RefMod>.Read) and the
    // arithmetic lives here.

    /// <summary>True when <paramref name="unscaled"/> at <paramref name="scale"/> carries a nonzero fraction —
    /// i.e. the ordinal position it denotes is NOT an integer (ISO §2023:8.4.2.3.4 GR1b / §2023:8.4.3.3.4 GR5)c)).
    /// A scale of zero is the ordinary integer item and can never be fractional.</summary>
    public static bool HasFraction(Int128 unscaled, int scale) =>
        scale > 0 && unscaled % Pow10Wide(scale) != 0;

    /// <summary>The integer ordinal position <paramref name="unscaled"/> at <paramref name="scale"/> denotes —
    /// the VALUE, de-scaled, truncating toward zero. The caller has already raised its position's exception
    /// condition for a fractional value (<see cref="HasFraction"/>); with that condition's checking OFF the
    /// truncated position is the lenient continue, matching the surrounding out-of-range scratch policy.
    /// <para>A NEGATIVE scale is a trailing-P item (<c>PIC 9P</c> stores <c>2</c> for the value 20 — the signed
    /// scale of <see cref="NumProfile.FractionDigits"/>), whose VALUE is the stored digits times 10^|scale|; reading
    /// the storage instead would position occurrence 2 for the subscript 20. A
    /// product past <c>long</c>'s range saturates by sign, as <see cref="Position(Int128)"/> does.</para></summary>
    public static long PositionOf(Int128 unscaled, int scale) => scale switch
    {
        > 0 => Position(unscaled / Pow10Wide(scale)),
        < 0 when unscaled == 0 => 0,
        // |unscaled| ≤ long.MaxValue and at most 18 places keep the product inside Int128 (< 10^37); beyond
        // either bound the value is past every table's range, so it saturates by sign.
        < 0 when -scale <= 18 && DecUnscaled.UAbs(unscaled) <= (UInt128)long.MaxValue => Position(unscaled * Pow10Wide(-scale)),
        < 0 => unscaled > 0 ? long.MaxValue : long.MinValue,
        _ => Position(unscaled),
    };

    /// <summary>The <see cref="PositionOf(Int128, int)"/> twin for an UNSIGNED-WIDE value (a 16-byte unsigned
    /// COMP-5 item's [0, 2^128) range, kb/Work R10): truncated toward zero and SATURATED to <c>long</c>, never
    /// wrapped — the <c>(Int128)</c> cast of a value at or above 2^127 is negative, which is how a huge unsigned
    /// interval or position read as "less than one". A positive scale divides (exact);
    /// a NEGATIVE scale multiplies by 10^|scale| and saturates once the product leaves the <c>long</c> range.</summary>
    public static long PositionOf(UInt128 unscaled, int scale)
    {
        if (scale > 0) return Position(unscaled / Pow10U(scale));
        if (scale == 0 || unscaled == 0) return Position(unscaled);
        // |unscaled| ≤ long.MaxValue and at most 18 places keep the product inside UInt128; beyond either bound
        // the value is past every table's range, so it saturates.
        return -scale <= 18 && unscaled <= (UInt128)long.MaxValue ? Position(unscaled * Pow10U(-scale)) : long.MaxValue;
    }

    /// <summary>⛔ THE ONE NARROWING of a wide position value to the <c>long</c> every table/ref-mod accessor
    /// takes, and it SATURATES rather than wraps. ISO §2023:8.4.2.3.4 GR2: "If the value of the subscript is not a
    /// positive integer or is less than one or is greater than the highest permissible occurrence number, the
    /// EC-BOUND-SUBSCRIPT exception condition is set to exist" — so an out-of-range position MUST stay
    /// out of range on the way in. A plain <c>(long)</c> cast is the opposite: it wraps, and a wrapped value can
    /// land back INSIDE 1..n, converting a condition the standard requires to be detected into a silent wrong
    /// answer. (The same reasoning the D18 §2023:15.4 segment temp is sized by: "high-order truncation could WRAP an
    /// out-of-range subscript into an in-range one".) Reachable from every wide carrier — a &gt;18-digit
    /// item, an unsigned BINARY-CAPACITY container, and an alphanumeric image decoded by
    /// <see cref="FromAlphanumeric"/>, which returns up to 38 digits.</summary>
    [GeneratedCodeCallable]
    public static long Position(Int128 value) =>
        value > long.MaxValue ? long.MaxValue : value < long.MinValue ? long.MinValue : (long)value;

    /// <inheritdoc cref="Position(Int128)"/>
    [GeneratedCodeCallable]
    public static long Position(UInt128 value) =>
        value > (UInt128)long.MaxValue ? long.MaxValue : (long)value;

    // ── The position of an EXPRESSION, on the carrier the expression evaluated on ─────────────
    // A subscript or reference-modifier bound that is an arithmetic expression (or a floating-point item) is
    // evaluated once, as a statement pre-operation, and these intakes ask the integrality question of the value the
    // native or standard intermediate HOLDS — docs/CONFORMANCE.md DOC-A.1-124 — before anything stores it. The
    // scaled carrier needs no new intake (HasFraction / PositionOf above); the SDIDI and binary64 carriers are below.

    /// <summary>True when the binary64 value has a nonzero fraction: a finite value is an integer exactly when it
    /// equals its own truncation (COMP-2 <c>2.0</c> is, <c>2 + 1.0E-10</c> is not). ±∞ and NaN are not fractional —
    /// they are out of every range, which each consumer's range test answers. THE ONE binary64 integrality
    /// predicate: the §2023:15.3 type-6 intrinsic intake and the two position intakes ask it.</summary>
    public static bool HasFraction(double value) => double.IsFinite(value) && value != Math.Truncate(value);

    /// <summary>The integer ordinal position an SDIDI value denotes, truncated toward zero and SATURATED to
    /// <c>long</c> (<see cref="Position(Int128)"/>'s reason: an out-of-range position must stay out of range). The
    /// caller has already raised its position's condition for a fractional value (<see cref="CobolDec.HasFraction"/>).
    /// A magnitude past the <c>long</c> range — which the Int128 truncation could not even form for a large exponent —
    /// saturates by sign before it is truncated.</summary>
    public static long PositionOf(CobolDec value)
    {
        double approx = value.ToDouble();
        if (approx >= 9.2e18) return long.MaxValue;
        if (approx <= -9.2e18) return long.MinValue;
        return Position(value.TruncatedInteger());
    }

    /// <summary>The integer ordinal position a binary64 value denotes, truncated toward zero and saturated to
    /// <c>long</c>; NaN denotes no position and reads as 0, which every table and every reference modification
    /// rejects as "less than one" (§2023:8.4.2.3.4 GR2, §2023:8.4.3.3.4 GR5)c)).</summary>
    public static long PositionOf(double value) =>
        double.IsNaN(value) ? 0
        : value >= 9.2e18 ? long.MaxValue
        : value <= -9.2e18 ? long.MinValue
        : (long)Math.Truncate(value);

    // ── The position of an EXPRESSION, at the capacity of the 38-digit segment temporary ────────
    // The statement pre-operation that materializes a subscript expression stores its integer position into a
    // compiler temporary (BoundPositionValue). The temporary holds up to 38 digits, so the position it carries is
    // the EXACT integer for every value a native intermediate can form, where the 19-digit temporary it replaced
    // held only the long-saturated one — and the subscript read (CobolPosition<PositionUse.Subscript>.Read) then names the true value in
    // EC-BOUND-SUBSCRIPT's detail. A value past the temporary's capacity SATURATES to it by sign: it is still out of
    // every table's range (§2023:8.4.2.3.4 GR2), and a store that wrapped it modulo 10^38 could land it back inside.

    /// <summary>The largest magnitude the 38-digit position temporary holds: 10^38 − 1.</summary>
    private static Int128 PositionTempMax => Pow10Wide(38) - 1;

    private static Int128 ClampToTemp(Int128 value) =>
        value > PositionTempMax ? PositionTempMax : value < -PositionTempMax ? -PositionTempMax : value;

    /// <summary>The integer <paramref name="unscaled"/> at <paramref name="scale"/> denotes, truncated toward zero
    /// and saturated to the 38-digit position temporary. The caller has already raised its position's condition for
    /// a fractional value (<see cref="HasFraction(Int128, int)"/>). A NEGATIVE scale is a trailing-P value, its
    /// storage times 10^|scale| (<see cref="PositionOf(Int128, int)"/>'s reading).</summary>
    public static Int128 PositionOfWide(Int128 unscaled, int scale)
    {
        if (scale >= 0) return ClampToTemp(scale == 0 ? unscaled : unscaled / Pow10Wide(scale));
        if (unscaled == 0) return 0;
        // |unscaled| ≥ 1 and at most 37 places keep the product inside Int128; beyond either bound the value is
        // past the temporary's capacity, so it saturates by sign.
        if (-scale > 37 || DecUnscaled.UAbs(unscaled) > (UInt128)(PositionTempMax / Pow10Wide(-scale))) return unscaled > 0 ? PositionTempMax : -PositionTempMax;
        return unscaled * Pow10Wide(-scale);
    }

    /// <summary><see cref="PositionOfWide(Int128, int)"/> for an SDIDI value, which IS an unscaled significand at a
    /// scale (<c>Sig × 10^Exp</c>): the same exact saturation, never a binary64 approximation of the magnitude — the
    /// double nearest 10^38 is 99999999999999997748809823456034029568, below it, so a pre-check written at 1e38
    /// saturated values the temporary holds exactly (train 1053 review). An exponent more than 38 places below the
    /// point leaves no integer digit of an Int128 significand.</summary>
    public static Int128 PositionOfWide(CobolDec value) =>
        value.Exp < -38 ? 0 : PositionOfWide(value.Sig, -value.Exp);

    /// <summary>The magnitude below which a binary64 value converts to <c>Int128</c> (whose range ends near
    /// 1.7014e38). It guards only that conversion; the temporary's capacity, 10^38 − 1, is <see cref="ClampToTemp"/>'s,
    /// applied to the exact converted value (a pre-check at 1e38 had the SDIDI arm's flaw).</summary>
    private const double Int128Safe = 1.7e38;

    /// <summary><see cref="PositionOfWide(Int128, int)"/> for a binary64 value; NaN denotes no position and reads as
    /// 0, as <see cref="PositionOf(double)"/> reads it.</summary>
    public static Int128 PositionOfWide(double value) =>
        double.IsNaN(value) ? 0
        : value >= Int128Safe ? PositionTempMax
        : value <= -Int128Safe ? -PositionTempMax
        : ClampToTemp((Int128)Math.Truncate(value));

    /// <summary>The <see cref="Position(Int128)"/> narrowing to an <c>int</c> — for the consumers whose host
    /// parameter is an <c>int</c>: a reference-modifier position or length, a GO TO … DEPENDING selector, an
    /// ADVANCING or LINAGE line count, an OCCURS DEPENDING current count. The same rule, the same
    /// reason: those consumers must not take a bare <c>(int)(…)</c> of the integer landing, because a C# cast WRAPS —
    /// <c>GO TO P1 P2 DEPENDING ON G</c> with <c>G = 4294967297</c> would go to P1 where ISO §2023:14.9.17.4 GR2 transfers
    /// nowhere, and a leftmost position of 4294967297 would read position 1 where §2023:8.4.3.3.4 GR5c raises
    /// EC-BOUND-REF-MOD. Saturation is the out-of-range answer at every one of them, because every range they
    /// test lies strictly inside the carrier: no item, record, page or table in this implementation has
    /// <c>int.MaxValue</c> positions, so a saturated value is still out of range; and the sign survives, so a
    /// negative value stays negative. A VALUE a consumer keeps (an ADVANCING count) is bounded at the carrier —
    /// docs/CONFORMANCE.md §3 "Integer operands and host carriers" documents it.</summary>
    [GeneratedCodeCallable]
    public static int Position32(Int128 value) => int.CreateSaturating(value);

    /// <summary>A COBOL integer LITERAL's value, for the emitter to fold a literal through <see cref="Position(Int128)"/>
    /// / <see cref="Position32"/> at COMPILE time, so a literal and a data item holding the same value can never
    /// narrow differently. A fixed-point literal has at most 31 digits (ISO §2023:8.3.3.3.2) and 10^31 &lt; 2^127, so
    /// every legal integer literal is exact here. A function's value folded to a literal can be past the carrier
    /// (<c>HIGHEST-ALGEBRAIC</c> of a 16-byte unsigned item is 2^128 - 1) and SATURATES at it, as both narrowings do.</summary>
    public static Int128 IntegerLiteralValue(string literal)
    {
        if (Int128.TryParse(literal, System.Globalization.NumberStyles.AllowLeadingSign,
                System.Globalization.CultureInfo.InvariantCulture, out Int128 value))
            return value;
        bool negative = literal.StartsWith('-');
        ReadOnlySpan<char> digits = literal.AsSpan(negative || literal.StartsWith('+') ? 1 : 0);
        if (digits.IsEmpty || digits.ContainsAnyExceptInRange('0', '9'))
            throw new FormatException($"'{literal}' is not an integer literal");
        return negative ? Int128.MinValue : Int128.MaxValue;
    }

    /// <summary>An unscaled/scale pair rendered as its plain decimal VALUE — for the diagnostic text of the two
    /// position conditions, so the message names the value the program computed (2.5) and never its storage (25).
    /// A negative scale is a trailing-P value, its storage times 10^|scale| (§2023:13.18.40.4 GR14's
    /// sweep): 1 at scale −2 is 100, never 1.</summary>
    public static string PlainValue(Int128 unscaled, int scale)
    {
        if (scale < 0 && unscaled != 0) return unscaled.ToString() + new string('0', -scale);
        if (scale <= 0) return unscaled.ToString();
        bool neg = unscaled < 0;
        Int128 mag = neg ? -unscaled : unscaled, div = Pow10Wide(scale);
        return $"{(neg ? "-" : "")}{mag / div}.{(mag % div).ToString().PadLeft(scale, '0')}";
    }

    /// <summary><see cref="PlainValue(Int128, int)"/> for an UNSIGNED-WIDE value (a 16-byte unsigned COMP-5 item's
    /// [0, 2^128) range), which an <see cref="Int128"/> cannot hold above 2^127 − 1.</summary>
    internal static string PlainValue(UInt128 unscaled, int scale)
    {
        if (unscaled <= (UInt128)Int128.MaxValue) return PlainValue((Int128)unscaled, scale);
        if (scale <= 0) return IntegerValueText(unscaled, scale);
        UInt128 div = Pow10U(scale);
        return $"{unscaled / div}.{(unscaled % div).ToString().PadLeft(scale, '0')}";
    }

    /// <summary>The INTEGER an unscaled/scale pair denotes, as its plain decimal text — the value truncated toward
    /// zero, which is the position <see cref="PositionOf(Int128, int)"/> narrows. For the diagnostic that must name
    /// the value the program computed when the position it narrowed to is the saturated <c>long</c>
    /// (<see cref="Occurrence"/>).</summary>
    internal static string IntegerValueText(Int128 unscaled, int scale) =>
        scale > 0 ? (unscaled / Pow10Wide(scale)).ToString(System.Globalization.CultureInfo.InvariantCulture)
                  : PlainValue(unscaled, scale);

    /// <inheritdoc cref="IntegerValueText(Int128, int)"/>
    internal static string IntegerValueText(UInt128 unscaled, int scale) =>
        scale > 0 ? (unscaled / Pow10U(scale)).ToString(System.Globalization.CultureInfo.InvariantCulture)
        : scale < 0 && unscaled != 0 ? unscaled.ToString(System.Globalization.CultureInfo.InvariantCulture) + new string('0', -scale)
        : unscaled.ToString(System.Globalization.CultureInfo.InvariantCulture);

    /// <summary><see cref="HasFraction(Int128, int)"/> for an UNSIGNED-WIDE value.</summary>
    internal static bool HasFraction(UInt128 unscaled, int scale) =>
        scale > 0 && unscaled % Pow10U(scale) != 0;

    /// <summary>
    /// The COBOL DISPLAY image of a fixed-point value: its unscaled digits, zero-padded on the left to the
    /// picture's digit count, with no decimal point (the point is implied). A signed item carries its sign per the
    /// receiver's <see cref="NumProfile.SignKind"/> (over-punch, separate sign, or a binary leading minus); an
    /// unsigned item is the bare magnitude.
    /// </summary>
    [GeneratedCodeCallable]
    public static string FormatDisplay(Int128 unscaled, in NumProfile receiver) =>
        receiver.Signed
            ? FormatDisplaySigned(unscaled, receiver)
            : FormatUnsignedDisplay(unscaled, receiver.Digits);

    /// <summary>The characters of a numeric item in STANDARD DATA FORMAT (§1985:IV.4.3.4), the size SEND counts: the
    /// zero-padded magnitude digits, and for a signed item the sign fused onto the last digit as a DISPLAY item of the same picture
    /// holds it (the S is "not counted in determining the size", §1985:VI.5.9.4 GR8d, so no character is added for it, unlike
    /// <see cref="FormatDisplay(Int128, in NumProfile)"/> whose binary sign is a leading minus).</summary>
    public static string FormatStandardData(Int128 unscaled, in NumProfile item) =>
        item.Signed
            ? FormatZoned(unscaled, unscaled < 0, item.Digits, NumericSign.TrailingOverpunch, item.SignEncoding)
            : FormatUnsignedDisplay(unscaled, item.Digits);

    /// <summary>Storage-form bridge (the <c>CobolPosition&lt;PositionUse.Subscript&gt;.Read</c> pattern): a numeric-DISPLAY field whose backing the
    /// post-bind whole-group analysis turned into its character IMAGE is already display-formatted — pass through.
    /// Lets the compiler emit ONE expression for an image view whose field's storage form is decided later.</summary>
    [GeneratedCodeCallable]
    public static string FormatDisplay(string image, in NumProfile receiver) => image;

    /// <summary>Store a (possibly spliced) DISPLAY image back into a numeric field — the write half of an image
    /// view over a numeric item (reference modification / a RENAMES span leaf, ISO §2023:8.4.3.3.4 GR6 / §2023:13.18.45). The
    /// overload set is the storage-form bridge: the <paramref name="current"/> dummy selects the conversion for
    /// the field's ACTUAL storage (native <c>long</c>/<c>Int128</c> → sign-aware decode; an image-stored string
    /// field keeps the image).</summary>
    [GeneratedCodeCallable]
    public static long StoreDisplay(string image, in NumProfile receiver, long current) =>
        (long)ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static Int128 StoreDisplay(string image, in NumProfile receiver, Int128 current) =>
        ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static string StoreDisplay(string image, in NumProfile receiver, string current) => image;

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    /// <remarks>The unsigned-carrier bridges (kb/Work R10): the parsed image of an unsigned item is a
    /// non-negative digit run of at most 31 positions, so the casts are exact.</remarks>
    [GeneratedCodeCallable]
    public static ulong StoreDisplay(string image, in NumProfile receiver, ulong current) =>
        (ulong)ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, ulong)"/>
    [GeneratedCodeCallable]
    public static UInt128 StoreDisplay(string image, in NumProfile receiver, UInt128 current) =>
        (UInt128)ParseDisplay(image, receiver);

    // ⛔ THE OVER-PUNCH TABLES LIVE IN ZonedSign, NOT HERE. They are not private consts on
    // this type: the CLASS CONDITION's valid-sign set would then be written a second time in CobolClass —
    // one rule in two places, and a copy to move whenever the over-punch convention option changes.

    /// <summary>
    /// The DISPLAY image of a <b>signed</b> fixed-point value, applying the receiver's sign convention to the
    /// zero-padded magnitude digits (DESIGN §6.4):
    /// <list type="bullet">
    ///   <item><see cref="NumericSign.TrailingOverpunch"/>/<see cref="NumericSign.LeadingOverpunch"/> — fuse the
    ///         sign onto the last / first digit via the program's <see cref="ZonedSign"/> tables (ISO §2023:13.18.52.4
    ///         GR4 / GR5, Annex A.1 item 177 — the convention is <c>receiver.SignEncoding</c>, kb/Work PB803);</item>
    ///   <item><see cref="NumericSign.LeadingSeparate"/>/<see cref="NumericSign.TrailingSeparate"/> — a leading /
    ///         trailing <c>+</c>/<c>-</c> character (always present);</item>
    ///   <item><see cref="NumericSign.BinaryMinus"/> — a leading <c>-</c> only when negative (positive/zero bare).</item>
    /// </list>
    /// </summary>
    public static string FormatDisplaySigned(Int128 unscaled, in NumProfile receiver) =>
        FormatDisplaySigned(unscaled, unscaled < 0, receiver);

    /// <summary>The signed DISPLAY image with the sign given APART from the magnitude — the only way to write a
    /// NEGATIVE ZERO, which a value cannot be (<see cref="RetainSign"/>).</summary>
    private static string FormatDisplaySigned(Int128 unscaled, bool neg, in NumProfile receiver) =>
        FormatZoned(unscaled, neg, receiver.Digits, receiver.SignKind, receiver.SignEncoding);

    // ── THE ONE ZONED IMAGE WRITER ──────────────────────────────────────────────────────────────
    //
    // Every DISPLAY image of a fixed-point value (unsigned, over-punched, separate-signed or binary-minus, and the
    // STANDARD DATA FORMAT image SEND counts) is ONE string written in place: the low digits straight into the
    // result (WriteDigits), the sign fused onto a digit position or written into its own position. Before it the
    // writer formatted the magnitude (ToString), padded it (PadLeft) and then rebuilt the whole string to place the
    // sign: two substrings and a concatenation for an over-punch, which under the default SignEncoding.Ibm is EVERY
    // signed image, positive or not, because the IBM positive table is not the plain digits. The R2 performance
    // review measured it on the MOVEHOT hot path (FormatImage twice per pass); the image characters are unchanged.

    /// <summary>The zoned image of <paramref name="unscaled"/>'s low <paramref name="digits"/> digits carrying the
    /// sign <paramref name="neg"/> under <paramref name="kind"/>: a trailing or leading over-punch through the
    /// program's <see cref="ZonedSign"/> tables (§2023:13.18.52.4 GR4 / GR5, Annex A.1 item 177; the convention is
    /// <paramref name="encoding"/>, kb/Work PB803), a trailing or leading separate <c>+</c>/<c>-</c> (always
    /// present), or a leading <c>-</c> only when negative (<see cref="NumericSign.BinaryMinus"/>). A picture with no
    /// digit positions has nothing to punch: its over-punched image is empty.</summary>
    private static string FormatZoned(Int128 unscaled, bool neg, int digits, NumericSign kind, SignEncoding encoding)
    {
        if (digits < 0) digits = 0;
        var layout = new ZonedLayout(kind);   // where the sign sits and how wide it is
        int length = digits + layout.ExtraWidth(neg);
        if (length == 0) return "";
        return string.Create(length, (Magnitude: LowDigits(unscaled, digits), Neg: neg, Layout: layout, Encoding: encoding),
            static (image, z) =>
            {
                int at = z.Layout.SignIndex(image.Length);
                if (z.Layout.ExtraWidth(z.Neg) == 1)
                {
                    // A separate sign, or a binary minus of a negative value: a character of its own beside the digits.
                    image[at] = z.Neg ? '-' : '+';
                    WriteDigits(z.Layout.Leading ? image[1..] : image[..^1], z.Magnitude);
                    return;
                }
                WriteDigits(image, z.Magnitude);
                if (z.Layout.Overpunch) image[at] = ZonedSign.Punch(z.Encoding, image[at] - '0', z.Neg);
            });
    }

    /// <summary>The magnitude of <paramref name="value"/>'s low <paramref name="digits"/> decimal digits: the part of
    /// a value that a picture of that many digit positions holds.</summary>
    private static UInt128 LowDigits(Int128 value, int digits)
    {
        if (digits <= 0) return 0;
        Int128 v = value % Pow10Wide(digits);
        return (UInt128)(v < 0 ? -v : v);
    }

    /// <summary>Write <paramref name="magnitude"/> (below 10^<c>digits.Length</c>) into <paramref name="digits"/> as
    /// its zero-padded decimal digits, most significant first: the one place a DISPLAY image's digit run is laid
    /// out. The 128-bit division runs only while the magnitude is past the 64-bit range.</summary>
    private static void WriteDigits(Span<char> digits, UInt128 magnitude)
    {
        int i = digits.Length - 1;
        for (; i >= 0 && magnitude > ulong.MaxValue; i--)
        {
            digits[i] = (char)('0' + (int)(magnitude % 10));
            magnitude /= 10;
        }
        ulong m = (ulong)magnitude;
        for (; i >= 0; i--)
        {
            digits[i] = (char)('0' + (int)(m % 10));
            m /= 10;
        }
    }

    /// <summary>The DISPLAY image of an unsigned integer with <paramref name="digits"/> digit positions: the
    /// magnitude's low <paramref name="digits"/> digits, zero-padded.</summary>
    [GeneratedCodeCallable]
    public static string FormatUnsignedDisplay(Int128 value, int digits) =>
        digits <= 0 ? "" : string.Create(digits, LowDigits(value, digits), static (image, m) => WriteDigits(image, m));

    /// <summary>
    /// ⛔ THE TEXT IMAGE OF AN INTRINSIC FUNCTION'S RETURNED VALUE (DA2). A function's value lives in a
    /// "temporary elementary data item" (ISO §2023:15.4) whose characteristics, under native arithmetic, are
    /// explicitly <b>defined by the implementor</b> (§2023:15.4.1); §2023:14.9.11.4 GR1 likewise makes any conversion
    /// between a DISPLAY operand and the device implementor-defined. WiseOwl COBOL's determination — documented as
    /// an Annex A.1 item — is the <b>literal form of the value</b>: the significant digits with no leading-zero
    /// padding, a leading <c>-</c> when negative, and a decimal point followed by exactly
    /// <paramref name="scale"/> fraction digits when the value is scaled.
    /// <para>
    /// ⛔ WHY THIS RULE AND NOT A FIXED FIELD WIDTH: an intrinsic whose arguments are all literals is FOLDED at
    /// compile time to a numeric literal, and a numeric literal renders as its own text (<c>DISPLAY 42</c> →
    /// <c>42</c>). If a computed result rendered in a padded fixed width instead, then
    /// <c>DISPLAY FUNCTION LENGTH(X)</c> and <c>DISPLAY FUNCTION ORD(C)</c> would print in different formats for
    /// no reason a COBOL programmer can see — the optimization would have become OBSERVABLE. One rule, so the
    /// fold cannot be detected.
    /// </para>
    /// </summary>
    /// <param name="deSign">⛔ §2023:14.9.25.4 GR6a — "If the sending operand is described as being signed numeric, the
    /// operational sign is not moved." True for every context that MOVES this value to an alphanumeric/national/
    /// edited receiver, compares it as text (§2023:8.8.4.2.5 routes that through the MOVE rules), or INSPECTs it: the
    /// MAGNITUDE travels, never the sign. This is a GENERAL rule with no implementor latitude — the §2023:15.4.1 /
    /// §2023:14.9.11.4 GR1 latitude this determination rests on covers the FORM of the text, not whether the sign
    /// travels. False for DISPLAY, where the sign IS part of the value being shown.</param>
    /// <param name="commaMode">⛔ The decimal separator is the PROGRAM'S: under DECIMAL-POINT IS COMMA
    /// "the character written in numeric literals to represent the decimal separator shall be the comma" (§2023:12.3.7.4
    /// GR14 a), and this text IS the literal form of the value — the same image <c>DISPLAY 1,5</c> gives the literal
    /// (DOC-A.1-56), which is why <c>DISPLAY FUNCTION NUMVAL("1,5")</c> must agree with it, as it does
    /// in GnuCOBOL 3.2. The emitter passes the referencing unit's mode (a returned value is a temporary of the unit
    /// that evaluates it); false is the C#-facing '.' radix of a compile-time fold's canonical text
    /// (<c>AlgebraicRanges.Decimalize</c>), which never reaches COBOL source.</param>
    [GeneratedCodeCallable]
    public static string FormatFunctionText(Int128 unscaled, int scale, bool deSign = false, bool commaMode = false) =>
        // The magnitude is the UNSIGNED one: negating the signed value leaves Int128.MinValue (-2^127) NEGATIVE,
        // which printed as "--170141…" here.
        FunctionText(unscaled < 0, DecUnscaled.UAbs(unscaled).ToString(CultureInfo.InvariantCulture), scale, deSign, commaMode);

    /// <summary>The same text for a returned value carried on the EXACT WIDE intermediate (<paramref name="value"/> at
    /// <paramref name="scale"/> fraction digits): every digit of an exact function's value over an argument expression
    /// past the <see cref="Int128"/> carrier, as a MOVE to an alphanumeric item or a STRING sends it.</summary>
    [GeneratedCodeCallable]
    public static string FormatWideFunctionText(CobolWide value, int scale, bool deSign = false, bool commaMode = false) =>
        FunctionText(value.Sign < 0, value.MagnitudeDigits(), scale, deSign, commaMode);

    /// <summary>The same text for a returned value carried as a run-time-scaled exact value (<see cref="CobolExact"/>,
    /// e.g. <c>ABS (P + NUMVAL ("2"))</c>): its wide form's every digit, or its SDIDI value's past the form (DOC-A.1-123).</summary>
    [GeneratedCodeCallable]
    public static string FormatExactFunctionText(CobolExact value, bool deSign = false, bool commaMode = false) =>
        value.TryWide(out CobolWide wide, out int scale)
            ? FormatWideFunctionText(wide, scale, deSign, commaMode)
            : value.Image.ToFunctionText(deSign, commaMode);

    /// <summary>The ONE statement of the literal-form text, over a value given as its sign and the digits of its unscaled magnitude.</summary>
    private static string FunctionText(bool negative, string digits, int scale, bool deSign, bool commaMode)
    {
        bool neg = negative && !deSign;
        string body;
        if (scale <= 0)
        {
            // A NEGATIVE scale is a P-scaled value: the Ps are trailing zeros that occupy no storage
            // (§2023:13.18.40.4 GR14 symbol P, operations b)), so they are restored here.
            body = scale < 0 ? digits + new string('0', -scale) : digits;
        }
        else
        {
            // Left-pad so a value smaller than one full unit still shows the leading "0." (1 unscaled at
            // scale 2 is 0.01, never .01).
            digits = digits.PadLeft(scale + 1, '0');
            body = digits[..^scale] + (commaMode ? ',' : '.') + digits[^scale..];
        }
        return neg ? "-" + body : body;
    }

    /// <summary>⛔ THE CHARACTERS A NUMERIC VALUE WITH NO STATED REPRESENTATION SENDS TO A GROUP: its DIGITS, in the order the
    /// text carries them, with neither the sign nor the decimal separator (docs/CONFORMANCE.md D-B4).
    /// §2023:14.9.25.4 GR4 preserves a sender's internal representation, and a numeric literal states none; a numeric or integer
    /// function's returned value states none either (§2023:15.2 4)-5) give it "an operational sign" and no usage, and §2023:15.4.1 leaves
    /// its "characteristics and representation" to the implementor under native arithmetic), so the owner's determination for
    /// the literal is the one for the value. THE ONE READER of that rule: the compiler calls it on a literal's canonical text
    /// when it writes the emitted string, and the emitted code calls it on a function value's run-time text, so a function the
    /// compiler folded to a literal and the same call evaluated at run time send the same characters.
    /// <para>A floating-point text sends the digits of its SIGNIFICAND as written - <c>1.5E+3</c> sends 15, never the digits of
    /// the scaled value, and never the exponent (a literal with a large exponent must not become thousands of characters);
    /// cobc 3.2.0 does the same for a literal.</para></summary>
    /// <param name="text">A numeric value's text: an optional sign, digits with at most one decimal separator ('.' or ',',
    /// the program's DECIMAL-POINT mode, §2023:12.3.7.4 GR14a, and an optional exponent.</param>
    [GeneratedCodeCallable]
    public static string GroupDigits(string text)
    {
        int end = text.IndexOfAny(['E', 'e']);
        ReadOnlySpan<char> significand = end >= 0 ? text.AsSpan(0, end) : text;
        int count = 0;
        foreach (char c in significand)
            if (c is >= '0' and <= '9') count++;
        if (count == text.Length) return text;   // the common case, a bare digit run: no copy
        Span<char> digits = count <= 128 ? stackalloc char[count] : new char[count];
        int at = 0;
        foreach (char c in significand)
            if (c is >= '0' and <= '9') digits[at++] = c;
        return new string(digits);
    }

    /// <summary>⛔ THE CHARACTERS OF A NUMERIC ARGUMENT THAT IS NO DATA ITEM, WHERE NO DESCRIPTION OF A FORMAL SIZES THEM: its digits (<see cref="GroupDigits"/>), a negative value's
    /// sign over-punched on the last one. ISO §2023:14.2.3 GR9 makes the record of an ANY LENGTH formal parameter "a data item of the same category, usage, and length as the
    /// argument", so a literal or a function's value is the DISPLAY item of the digits it is written with (docs/CONFORMANCE.md DOC-A.1-92), signed when it is negative, and keeps
    /// the sign the way that item holds it. The compiler calls it on a literal's text, the emitted code on a function value's.</summary>
    /// <param name="text">The value's text, as <see cref="GroupDigits"/> reads it.</param>
    /// <param name="encoding">The program's over-punch convention.</param>
    [GeneratedCodeCallable]
    public static string SignedDigits(string text, SignEncoding encoding)
    {
        string digits = GroupDigits(text);
        if (text is not ['-', ..] || digits.Length == 0) return digits;
        bool negative = digits.AsSpan().ContainsAnyExcept('0');
        return string.Concat(digits.AsSpan(0, digits.Length - 1), [ZonedSign.Punch(encoding, digits[^1] - '0', negative)]);
    }

    // ── THE ALPHANUMERIC SENDING OPERAND (ISO §2023:14.9.25.4 GR6d) ─────────────────────────────────────────────
    //
    // GR6 d) governs "when a numeric or numeric-edited item is the receiving item". Its three clauses about an
    // ALPHANUMERIC or NATIONAL sending operand are THREE SEPARATE QUESTIONS, and each has exactly one method
    // here — that separation is the point of this block (one mechanism):
    //
    //   d) 3     — HOW BIG is the operand:  the SIZE RULE       → FromAlphanumeric        (the rightmost 31)
    //   d) 1     — is its content VALID:    EC-DATA-INCOMPATIBLE → FromAlphanumericSending (the checked read)
    //   §2023:14.6.13.2 — what the digits decode to when it is not   → DigitMagnitude          (the tolerant scan)
    //
    // ⛔ DigitMagnitude IS NOT A SPELLING OF FromAlphanumeric. The size rule belongs to the alphanumeric SENDING
    // OPERAND and to nothing else: a caller decoding an image whose size is already fixed by its OWN data
    // description — a numeric item's character image on the storage-form bridges (CobolPosition<PositionUse.Subscript>.Read,
    // CobolPosition<PositionUse.RefMod>.Read), or GR6 d) 3 b)'s figurative
    // replication across the RECEIVER's digit positions — takes DigitMagnitude, because the standard asks no size
    // question of them at all.
    //
    // MEASURED, so that the next reader does not have to re-derive it: those bridges DO see 32-character images
    // today (a PIC S9(31) SIGN TRAILING SEPARATE leaf under a whole-group MOVE images as 31 digits plus the sign
    // character — probed), and routing them through the capped entry was tried and changed NO answer, because the
    // position the window would drop is a leading zero in every reachable case. The split is therefore not a bug
    // fix on those paths; it is what stops the NEXT change to the alphanumeric sending rule — a widened window, a
    // sign reading, a raise — from silently becoming a change to five callers that never asked for it.

    /// <summary>The deterministic digit decode of a character image whose SIZE is already fixed by its own data
    /// description — no size rule is applied here (ISO §2023:14.6.13.2: incompatible content in a numeric context is
    /// undefined, and WiseOwl COBOL's determination is deterministic — a non-digit position contributes no digit, an
    /// all-non-digit or empty image is 0). The unsigned MAGNITUDE only: no operational sign is decoded.
    /// <para>⛔ An ALPHANUMERIC or NATIONAL SENDING OPERAND takes <see cref="FromAlphanumeric"/> instead, which
    /// applies §2023:14.9.25.4 GR6d 3's 31-character size rule before this scan.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 DigitMagnitude(string image) => DigitMagnitude(image.AsSpan());

    /// <inheritdoc cref="DigitMagnitude(string)"/>
    /// <remarks>The span overload is the core, so <see cref="FromAlphanumeric"/>'s 31-position window costs no
    /// allocation — it slices rather than substrings. The emitted C# always passes a <c>string</c> and binds to
    /// the overload above.</remarks>
    [GeneratedCodeCallable]
    public static Int128 DigitMagnitude(ReadOnlySpan<char> image) => DigitMagnitude(0, image);

    /// <summary>The scan of <see cref="DigitMagnitude(ReadOnlySpan{char})"/> continuing from the digits already read,
    /// <paramref name="leading"/>: the leading over-punch decode seeds it with the punched first digit.</summary>
    private static Int128 DigitMagnitude(Int128 leading, ReadOnlySpan<char> image)
    {
        Int128 mag = leading;
        foreach (char c in image)
            if (c is >= '0' and <= '9') mag = mag * 10 + (c - '0');
        return mag;
    }

    /// <summary>⛔ THE SIZE OF AN ALPHANUMERIC SENDING OPERAND, AND THE REASON THE Int128 CARRIER IS UNREACHABLE
    /// (ISO §2023:14.9.25.4 GR6d 3). When the sending operand is described as alphanumeric or
    /// national it "is treated as if it were an unsigned integer of category numeric" whose size the standard
    /// CAPS: a) "the number of digits is the number of character positions in the sending data item unless the
    /// number of character positions is greater than 31, in which case the rightmost 31 character positions are
    /// used"; c) for a literal, "if the number of characters exceeds 31, the size of the sending operand is 31
    /// digits and only the rightmost 31 characters in the literal are used". Both clauses say the same thing —
    /// the rightmost 31 CHARACTER POSITIONS — so one window serves both.
    /// <para>The cap is on CHARACTER POSITIONS, not on digit characters: §2023:14.6.13.2 lets a non-digit position
    /// contribute no digit, so the window is taken over the IMAGE and only then scanned
    /// (<see cref="DigitMagnitude"/>). <c>"12X4567890123456789012345678901234"</c> and
    /// <c>"1234567890123456789012345678901234"</c> therefore give different answers, as they must.</para>
    /// <para>Without the cap the accumulator consumed every position of the operand and a 39-character digit run
    /// WRAPPED the signed Int128: <c>MOVE A40 TO PIC 9(9)</c> stored 838277934 where §2023:14.6.8.2 GR4's
    /// decimal-point alignment of the capped operand gives 234567890 — a silent wrong answer on ordinary source
    /// at every edition. 31 digits &lt; 10^31 &lt; Int128.MaxValue, so with the cap in place no alphanumeric
    /// operand can reach the carrier at all.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 FromAlphanumeric(string image)
    {
        ReadOnlySpan<char> s = image;
        return DigitMagnitude(s.Length > MaxSendingCharacterPositions ? s[^MaxSendingCharacterPositions..] : s);
    }

    /// <summary>§2023:14.9.25.4 GR6d 3 a) / c): the number of character positions of an alphanumeric or national
    /// sending operand that a numeric receiver sees.</summary>
    public const int MaxSendingCharacterPositions = 31;

    /// <summary>The CHECKED read of an alphanumeric or national sending operand moving to a numeric or
    /// numeric-edited receiver (ISO §2023:14.9.25.4 GR6d 1's closing sentence): "Otherwise, if the
    /// content of the sending operand would result in a false value in a numeric class condition, the
    /// EC-DATA-INCOMPATIBLE exception condition is set to exist, and the results of the execution of the MOVE
    /// statement are undefined." The class condition is §2023:8.8.4.4.4 GR3n 2 — a non-numeric-category operand is
    /// numeric iff its content "consists entirely of the characters 0, 1, 2, 3, …, 9" — so the ONE predicate
    /// <see cref="CobolClass.IsNumeric"/> answers it, including the zero-length answer (GR1: false).
    /// <para>The exact twin of <see cref="ParseImageSending"/>, which carries §2023:14.6.13.2 GR2 for a numeric
    /// sending item; that rule cannot cover this case, because an alphanumeric item holding <c>"Q"</c> is
    /// perfectly valid for its OWN data description — it is the MOVE that asks a numeric question of it. With
    /// checking OFF the flag test short-circuits before the scan and the tolerant decode stands, which is
    /// conformant precisely because the standard makes the result undefined here.</para>
    /// <para>⛔ The raise is the WHOLE content's, not the capped window's: d) 1 speaks of "the content of the
    /// sending operand" and is evaluated before d) 3 narrows it, so <c>PIC X(40) VALUE "Q0000…"</c> raises even
    /// though its rightmost 31 positions are all digits.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 FromAlphanumericSending(string image)
    {
        if (ExceptionState.IsChecked(CheckedCondition.DataIncompatible) && !CobolClass.IsNumeric(image))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                "the content of an alphanumeric or national sending operand is not numeric "
                + "(ISO §2023:14.9.25.4 GR6 d) 1 — it would result in a false value in a numeric class condition)");
        return FromAlphanumeric(image);
    }

    /// <summary>
    /// Decode a USAGE DISPLAY numeric item's character image back to its unscaled <see cref="long"/> value — the
    /// inverse of <see cref="FormatDisplay"/> (DESIGN §6.4). The image is the zoned digit run at the item's
    /// scale (no decimal point — the point is implied); the operational sign is decoded per the receiver's
    /// <see cref="NumProfile.SignKind"/> (over-punch, separate <c>+</c>/<c>-</c>, or a leading minus). Non-digit
    /// characters (e.g. the spaces a whole-group MOVE legitimately deposits — ISO/IEC 1989:2023 §2023:14.9.25.4 MOVE GR4 fills
    /// without consideration for subordinate items) contribute no digit; an all-non-digit image decodes to 0, since
    /// using incompatible data in a numeric context is undefined (§2023:14.6.13.2 / the EC-DATA-INCOMPATIBLE condition),
    /// so a deterministic 0 is conformant.
    /// </summary>
    [GeneratedCodeCallable]
    public static Int128 ParseDisplay(string image, in NumProfile receiver)
    {
        Int128 mag = ParseDisplayMagnitude(image, receiver, out bool negative);
        return negative ? -mag : mag;
    }

    /// <summary>The sign an item's image CARRIES — the one fact an <see cref="Int128"/> cannot hold for a
    /// zero (there is no negative zero in a value). For a zoned image, the same decode <see cref="ParseDisplay"/> performs, stopped
    /// before the magnitude is signed: an unsigned item, an empty image and a positive or unpunched sign answer
    /// false (ISO §2023:14.9.22.4 GR4d). For a PACKED-DECIMAL one, its sign nibble (DOC-A.1-215).</summary>
    [GeneratedCodeCallable]
    public static bool ImageIsNegative(string image, in NumProfile receiver)
    {
        if (receiver.ByteForm is NumericByteForm.Packed)
            return receiver.Signed && !string.IsNullOrEmpty(image) && PackedSignIsNegative(image[^1]);
        ParseDisplayMagnitude(image, receiver, out bool negative);
        return negative;
    }

    /// <summary>The characters INSPECT sees in a signed numeric item's image: "as though it had been moved to an unsigned numeric data item with length equal to the length of
    /// the signed item excluding any separate sign position" (ISO §2023:14.9.22.4 GR4 d). A separate sign is dropped and an over-punched digit is its plain digit; every other
    /// character stands as it is, a character an earlier INSPECT put there included, so <see cref="RetainSign"/> and this are inverses.</summary>
    [GeneratedCodeCallable]
    public static string InspectedDigits(string image, in NumProfile item)
    {
        if (string.IsNullOrEmpty(image)) return "";
        var layout = new ZonedLayout(item.SignKind);
        var sign = layout.Read(image, item.SignEncoding);
        if (sign.Separate) return image.Remove(sign.Index, 1);
        if (sign.Digit < 0) return image;
        return string.Create(image.Length, (Image: image, sign.Index, sign.Digit), static (chars, s) =>
        {
            s.Image.CopyTo(chars);
            chars[s.Index] = (char)('0' + s.Digit);
        });
    }

    /// <summary>⛔ THE IMAGE A SIGNED NUMERIC DISPLAY ITEM HOLDS AFTER INSPECT REPLACING OR CONVERTING: the replaced characters, beside the item's ORIGINAL SIGN
    /// (ISO §2023:14.9.22.4 GR4 d: "If identifier-1 is a signed numeric item, the original value of the sign is retained upon completion of the INSPECT statement").
    /// <paramref name="digits"/> is the item's digit positions as INSPECT left them, digits or not, produced from <see cref="InspectedDigits"/>, <paramref name="current"/> the item's image BEFORE the statement. The characters
    /// are stored as they are, digits or not: each matched occurrence "is replaced by literal-3" (GR17 b). A separate sign keeps its position beside them; an over-punched sign is
    /// written over the character of its position when that is a digit, a zero included, so a negative item whose digits all became zeros stays NEGATIVE ZERO (<c>00}</c>), which a
    /// store of the value could not write. A character that is not a digit in that position is stored as it is and no sign is written over it (docs/conformance D-INS5).</summary>
    [GeneratedCodeCallable]
    public static string RetainSign(string digits, string current, in NumProfile receiver)
    {
        var layout = new ZonedLayout(receiver.SignKind);
        bool negative = ImageIsNegative(current, receiver);
        if (layout.ExtraWidth(negative) > 0)
            return layout.Leading ? (negative ? "-" : "+") + digits : digits + (negative ? "-" : "+");
        if (!layout.Overpunch || digits.Length == 0) return digits;
        int at = layout.SignIndex(digits.Length);
        return !char.IsAsciiDigit(digits[at]) ? digits
            : string.Create(digits.Length, (digits, at, Sign: ZonedSign.Punch(receiver.SignEncoding, digits[at] - '0', negative)), static (image, s) =>
            {
                s.digits.CopyTo(image);
                image[s.at] = s.Sign;
            });
    }

    /// <summary>The magnitude half of <see cref="ParseDisplay"/>, with the decoded sign returned apart from it.
    /// <para>It reads the image in place: the digit scan is
    /// <see cref="DigitMagnitude(ReadOnlySpan{char})"/>'s, and only the sign carrier is read apart from it. A separate
    /// sign or a binary minus is not a digit, so the scan passes over it. An over-punched position decodes through
    /// <paramref name="receiver"/>'s <see cref="ZonedSign"/> tables (kb/Work PB803, the program's §2023:13.18.52.4 GR5b
    /// sign set) to its digit, which takes that position in the magnitude; a character in neither table (a plain digit
    /// under the IBM convention, or incompatible content, §2023:14.6.13.2) is scanned as it stands and the sign stays
    /// positive.</para></summary>
    private static Int128 ParseDisplayMagnitude(string image, in NumProfile receiver, out bool negative)
    {
        negative = false;
        if (string.IsNullOrEmpty(image)) return 0;
        ReadOnlySpan<char> s = image;
        if (!receiver.Signed) return DigitMagnitude(s);

        var sign = new ZonedLayout(receiver.SignKind).Read(s, receiver.SignEncoding);
        negative = sign.Negative;
        if (sign.Digit < 0) return DigitMagnitude(s);   // no punched digit: a separate sign or minus is no digit, and the scan passes it
        return sign.Index == 0 ? DigitMagnitude(sign.Digit, s[1..]) : DigitMagnitude(s[..^1]) * 10 + sign.Digit;
    }

    /// <summary>The guard digits a NESTED native quotient carries past its precision (numeric design D2): rounding happens
    /// ONCE, at the final transfer, so a nested quotient keeps fraction headroom for the operations above it. 14
    /// reproduces the legacy decimal accumulator's ~28-significant-digit behaviour the golden corpus encodes.</summary>
    public const int NestedQuotientGuardDigits = 14;

    /// <summary>⛔ THE ONE RULE FOR THE WORKING SCALE OF A NESTED NATIVE QUOTIENT, ON EVERY LANE (numeric design D2; CONFORMANCE.md DOC-A.1-123): the quotient is truncated at
    /// <c>max(receiver scale, precision) + </c><see cref="NestedQuotientGuardDigits"/>, where <paramref name="precision"/> is
    /// the fraction digits the quotient's OPERANDS carry (the larger of the two), never the guard digits an earlier quotient
    /// added, so the scale is the same at every depth of the expression. The compiler applies it at compile time wherever it
    /// knows the operands' precision (the scaled <see cref="Divide"/>, <c>CobolWide.DivTruncated</c>,
    /// <c>CobolDec.DivTruncatedToOdd</c>), and <see cref="CobolDecWithPrecision.DivTruncatedToOdd"/> applies it at run time
    /// to an operand whose precision only the run time knows (a NUMVAL value, a power, a function's result: the places it
    /// is held at, written or formed, <see cref="CobolDec.FractionDigits"/>): `NUMVAL ("0.000000000000001")` has 15
    /// fraction digits, so its half is never truncated to zero at a scale chosen without them. <paramref name="receiverScale"/> is 0 for a receiver-less expression (a relation).</summary>
    public static int NestedQuotientScale(int receiverScale, int precision) =>
        Math.Max(receiverScale, precision) + NestedQuotientGuardDigits;

    /// <summary>
    /// Divide two fixed-point operands and return the quotient as an unscaled integer at <paramref name="resultScale"/>
    /// fractional digits, rounding with <paramref name="mode"/>. Operands are given as unscaled integers with their
    /// own scales (<c>a/10^aScale ÷ b/10^bScale</c> rendered at <paramref name="resultScale"/>). The radix alignment
    /// (<c>a × 10^exp</c>) runs in <see cref="Int128"/> — an 18-significant-digit dividend scaled by the receiver's
    /// fraction digits exceeds the long range MID-computation even though the QUOTIENT fits (ISO §2023:8.8.1: arithmetic
    /// operates on the algebraic values; intermediate width is the implementor's problem, not the program's) — and an
    /// alignment that would leave Int128 is formed on the SDIDI instead (see the body).
    /// <para>A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> — §2023:14.7.5 case 2 — checked or NOT: the
    /// condition exists either way, and checking decides only its disposition (the SIZE ERROR phrase, an EC-SIZE
    /// declarative or PERFORM WHEN, else abnormal termination — CONFORMANCE.md DOC-A.1-70's determination for the
    /// unchecked §2023:14.6.13.1.3 GR8 case). This unchecked kernel returned 0 until, so
    /// <c>COMPUTE A = B / Z</c> stored 000 and the run went on.</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static Int128 Divide(Int128 a, int aScale, Int128 b, int bScale, int resultScale, CobolRounding mode)
    {
        if (b == 0) throw CobolSizeError.ZeroDivide();
        int exp = bScale + resultScale - aScale;     // quotient_unscaled = round(a × 10^exp / b)
        // ⛔ THE RADIX ALIGNMENT NEVER WRAPS (the DIVIDE sibling of the product's rule). The alignment multiplies the
        // dividend (or the divisor) by 10^|exp|, and a 31-digit dividend scaled by a receiver's fraction digits is
        // past Int128 although the QUOTIENT is not — `PIC 9(10)` over a `PIC 9V9(20)` divisor into
        // `PIC 9(10)V9(10)` needs 1.2e9 × 10^30. An unchecked multiply would wrap modulo 2^128 and the quotient of the
        // WRAPPED value would be stored silently. When the alignment fits the carrier (every ordinary shape) it is the
        // plain Int128 divide; when it does not, the quotient is formed on the SDIDI, which owns its exponent
        // (the same carrier a product past 38 digits takes, NumericRenderer.Multiply): 34 significant digits by
        // ROUND-TO-ODD (CobolDec.DivToOdd — an inexact quotient keeps an odd last digit, so the ONE rounding to the
        // result scale below, in any mode, equals rounding the exact quotient; a receiver holds ≤ 31 digit positions,
        // far inside the 34). A quotient the carrier cannot hold at that scale is the §2023:14.7.5 case-5 size error, never
        // a wrapped digit string.
        if (a == 0) return 0;                        // 0 ÷ b at any scale (b ≠ 0, checked above)
        bool fits = exp >= 0 ? WideningFits(a, exp) : WideningFits(b, -exp);
        // A dividend that scales up past the carrier: the exact quotient is formed on the 256-bit numerator and rounded
        // once by its true remainder (DecUnscaled.QuotientAtScale), so a receiver that holds more than the SDIDI's 34 digits
        // — a 16-byte COMP-5 item, 38 — still gets every digit. Only a scale-down
        // alignment (a divisor scaled past the carrier, whose quotient is below one unit of the carrier's own range) or
        // an exponent past 10^38 takes the SDIDI.
        if (!fits)
        {
            if (exp is >= 0 and <= 38) return DecUnscaled.QuotientAtScale(a, b, exp, mode);
            // ROUNDED MODE IS PROHIBITED asks the EXACT quotient (§2023:14.7.4.3 GR7), which the SDIDI's 34 digits below
            // may not show: a scale-down alignment leaves the whole (nonzero) dividend as the remainder, and past 10^38
            // the 256-bit remainder answers (the test DivideOrThrow made, now the one kernel's).
            if (mode == CobolRounding.Prohibited && (exp < 0 || DecUnscaled.QuotientHasRemainder(a, b, exp)))
                throw CobolSizeError.ProhibitedInexact();
            return CobolDec.DivToOdd(CobolDec.From(a, aScale), CobolDec.From(b, bScale))
                .ToUnscaledIntermediate(resultScale, mode);
        }
        Int128 num = a, den = b;
        if (exp >= 0) num *= Pow10Wide(exp); else den *= Pow10Wide(-exp);
        // Int128.MinValue has no signed negation (-MinValue is MinValue), so the sign-normalising step below would leave
        // a negative divisor or a wrong-signed dividend: both go through the magnitudes.
        if (num == Int128.MinValue || den == Int128.MinValue) return DivideByMagnitude(num, den, mode);
        if (den < 0) { num = -num; den = -den; }     // RoundDiv requires a positive divisor
        return RoundDiv(num, den, mode);
    }

    /// <summary>
    /// Integer division of <paramref name="value"/> by <paramref name="divisor"/> rounding the (nonzero) remainder
    /// per a COBOL ROUNDED mode — the kernel for scale reduction. GENERIC over the integer carrier so the
    /// <see cref="Int128"/> lane and the unsigned-wide <see cref="UInt128"/> lane (kb/Work R10) round by the ONE
    /// implementation rather than a hand-synced copy (the negative-value arms are simply unreachable for an
    /// unsigned carrier) — and <see cref="System.Numerics.BigInteger"/> for the one cold path that divides an exact
    /// binary64 expansion by a power of two (<c>CobolFloat.LowOrderDigits</c>). <paramref name="divisor"/>
    /// is positive (a power of ten, or that power of two).
    /// </summary>
    internal static T RoundDiv<T>(T value, T divisor, CobolRounding mode) where T : System.Numerics.INumber<T>
    {
        T q = value / divisor, rem = value % divisor;
        if (rem == T.Zero) return q;
        bool neg = value < T.Zero;
        // The away-from-zero unit is ±1 (the subtraction keeps the unsigned carrier from ever negating a UInt128).
        return RoundingRule.Bumps(mode, neg, q % (T.One + T.One) != T.Zero, T.Abs(rem), divisor)
            ? (neg ? q - T.One : q + T.One)
            : q;
    }

    /// <summary>⛔ THE LANDING OF A QUOTIENT FORMED ON UNSIGNED MAGNITUDES rounds the
    /// truncated magnitude <paramref name="q"/> once by its true remainder (<see cref="RoundingRule"/>) and returns it
    /// as an <see cref="Int128"/> with the sign applied. Signs are applied AFTER the magnitude arithmetic because the
    /// magnitude of <c>Int128.MinValue</c> is 2^127, which no <see cref="Int128"/> holds: negating the signed value leaves
    /// it NEGATIVE, so <c>Int128.MinValue ÷ −3</c> would come out negative and <c>Int128.MinValue ÷ −1</c> would come out
    /// <c>Int128.MinValue</c>. The one value only a NEGATIVE quotient can hold is that 2^127; any other quotient past
    /// <c>Int128.MaxValue</c> is the §2023:14.7.5 case-5 size error (EC-SIZE-OVERFLOW), never a wrapped digit string.
    /// PROHIBITED and a nonzero remainder raise <see cref="CobolSizeError.ProhibitedInexact"/> from the one rounding
    /// decision (§2023:14.7.4.3 GR7).</summary>
    internal static Int128 LandQuotient(UInt128 q, UInt128 rem, UInt128 divisor, bool negative, CobolRounding mode)
    {
        if (rem != 0 && RoundingRule.Bumps(mode, negative, !UInt128.IsEvenInteger(q), rem, divisor))
        {
            if (q == UInt128.MaxValue) throw CobolSizeError.QuotientOverflow();
            q++;
        }
        UInt128 limit = negative ? (UInt128)1 << 127 : (UInt128)Int128.MaxValue;
        if (q > limit) throw CobolSizeError.QuotientOverflow();
        return negative ? unchecked((Int128)(UInt128.Zero - q)) : (Int128)q;
    }

    /// <summary><see cref="Divide"/>'s aligned division when either operand is <c>Int128.MinValue</c> — the one signed
    /// value whose magnitude has no signed twin, so the sign-normalising negation <c>RoundDiv</c> needs is not total.</summary>
    private static Int128 DivideByMagnitude(Int128 num, Int128 den, CobolRounding mode)
    {
        UInt128 n = DecUnscaled.UAbs(num), d = DecUnscaled.UAbs(den);
        return LandQuotient(n / d, n % d, d, (num < 0) ^ (den < 0), mode);
    }

    /// <summary>10^n as an <see cref="Int128"/> (n in 0..38 — the wide intermediate range, DESIGN §18 #4)
    /// — a name-stable wrapper over the ONE <see cref="Pow10"/> table (DESIGN-runtime-library §2.3).
    /// Internal: <see cref="CobolEdit.TryFormat"/> uses it for the edited-receiver digit-capacity bound.</summary>
    internal static Int128 Pow10Wide(int n) => Pow10.AsWide(n);
}
