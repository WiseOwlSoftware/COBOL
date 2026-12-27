// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The value-level numeric engine for WiseOwl COBOL, operating on hardware-native integers (<see cref="long"/> and <see cref="Int128"/>).
/// </summary>
/// <remarks>
/// <para>A COBOL fixed-point datum is represented as a native integer holding its <b>unscaled</b> value (every
/// digit, with the decimal point implied by a compile-time scale): exactly the COBOL definition of fixed-point.
/// So the ordinary arithmetic paths are native integer math and never use the software <c>decimal</c> type;
/// <c>BigInteger</c> appears only off the fast path: exact values past the 256-bit form (<c>CobolBig</c>), BASECONVERT's digit
/// accumulation, the floating-point edit, and the exact expansion of a binary64 past the Int128 carrier in a truncating
/// landing (<c>CobolBig.LowOrderDigitsOfBinary64</c>).
/// Pictures wider than 18 digits (COBOL-2002+ allows 31-38) use the <c>Int128</c> value type (far cheaper than
/// <c>BigInteger</c>); <c>COMP-1</c>/<c>COMP-2</c> are <c>float</c>/<c>double</c> and bypass this engine.</para>
/// <para>COBOL arithmetic operates on the algebraic value of operands regardless of representation (ISO §2023:8.8.1):
/// the compiler aligns the scales of the operands and does the native integer operation, and the result is rescaled and
/// rounded here. <see cref="FixedPointStore"/> then stores it by the receiver's PICTURE and USAGE.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class CobolNum
{
    /// <summary>
    /// Rescale an unscaled integer from <paramref name="fromScale"/> to <paramref name="toScale"/> fractional
    /// digits: widening multiplies by a power of ten (exact); narrowing divides, rounding with <paramref name="mode"/>.
    /// </summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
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

    /// <summary>A value with its low-order <paramref name="places"/> digits dropped, rounded with <paramref name="mode"/>: the one narrowing of the signed and the
    /// unsigned carrier. A PICTURE P scaled receiver stands to the left of the decimal point (<c>PIC 9P(20)</c>'s scale is −20) and a value may have 38 fraction digits, so more
    /// digits may be dropped than the carrier has. Any carrier value is then below half a unit of the last place kept, and one tenth of a unit
    /// with its sign rounds as it does in every mode.</summary>
    internal static T Narrowed<T>(T value, int places, CobolRounding mode) where T : System.Numerics.INumber<T> =>
        places <= MaxPlaces ? RoundDiv(value, T.CreateChecked(Pow10Wide(places)), mode)
            : RoundDiv(value == T.Zero ? T.Zero : value < T.Zero ? T.Zero - T.One : T.One, T.CreateChecked(10), mode);

    /// <summary>Whether the exact widening <paramref name="value"/> × 10^<paramref name="up"/> is representable
    /// in the Int128 carrier: the one test the three widening siblings share
    /// (<see cref="RescaleEscape"/>, <see cref="RescaleChecked"/>, <see cref="FixedPointStore.TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/>).
    /// <para>It is also the test that decides whether a checked store may look at the aligned
    /// value at all. <see cref="Rescale"/>'s widening multiply wraps in the carrier, and a wrap can land back
    /// inside the receiver's capacity: <c>COMPUTE WC = 340282366920938463463374607432 ON SIZE ERROR</c> into
    /// <c>PIC S9(9)V9(9)</c> (a legal 30-digit literal, §2023:8.3.3.3.2) would wrap to 0.231788544, pass the capacity
    /// check, run NOT ON SIZE ERROR and overwrite the receiver where §2023:14.7.5 storing rule 2 requires it
    /// unchanged. The size error condition is a fact about the algebraic result ("further from zero than
    /// permitted for the associated resultant data item", §2023:14.7.5 case 3), never about a wrapped carrier.</para>
    /// <para>Returning false is a size error for every receiver whose capacity the carrier can express: the
    /// widest decimal capacity is 10^38 − 1 and every binary container up to a SIGNED 16-byte one is inside
    /// <see cref="Int128"/>, so a value the carrier cannot form at <paramref name="up"/> exceeds them all.
    /// (The same argument <c>CobolDec.ToUnscaledChecked</c> makes for the SDIDI lane.) The one
    /// container reaching past the carrier is an UNSIGNED 16-byte <c>COMP-5</c>, whose top half lies above the
    /// documented native intermediate (<c>docs/conformance</c> DOC-A.1-123: a scaled <see cref="Int128"/>,
    /// magnitude bound ≈ 1.7 × 10^38). An alignment landing there is the §2023:14.7.5 case-5 INTERMEDIATE range
    /// condition that item 179 (1) already documents as checked, so false is the right answer there too, and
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

    /// <summary>The exact power <paramref name="value"/>^<paramref name="n"/> of an unscaled value, for <paramref name="n"/> ≥ 1: square-and-multiply. The
    /// compiler chooses it where base digits × <paramref name="n"/> is at most the 38 digits an <c>Int128</c> holds, so no factor leaves the range.</summary>
    /// <param name="value">The value whose power is wanted, unscaled: the digits without the decimal point.</param>
    /// <param name="n">The exponent, 1 or more.</param>
    [GeneratedCodeCallable]
    public static Int128 Pow(Int128 value, int n)
    {
        Int128 power = 1;
        for (Int128 square = value; ; square *= square)
        {
            if ((n & 1) != 0) power *= square;
            if ((n >>= 1) == 0) return power;
        }
    }

    /// <summary>The size-error-CHECKED sibling of <see cref="Rescale"/> for a numeric-EDITED receiver's final
    /// transfer: under <see cref="CobolRounding.Prohibited"/> an inexact narrowing throws
    /// <see cref="CobolSizeError"/> (ISO §2023:14.7.4.3 GR7), and a widening the carrier cannot form throws the
    /// §2023:14.7.5 case-3 size error ("if, after radix point alignment and any applicable rounding specifications,
    /// the result of an arithmetic statement is further from zero than permitted for the associated resultant
    /// data item"), the caller's ON SIZE ERROR / EC-SIZE machinery catches either and leaves the receiver
    /// unchanged. Mirror of the numeric path's <see cref="FixedPointStore.TryStore(Int128, int, in NumProfile, CobolRounding, out Int128)"/>
    /// and the standard-decimal <c>CobolDec.ToUnscaledChecked</c>, so all three receiver categories agree.
    /// Every other mode rescales normally (a rounding mode is never a size error by rescale).
    /// <para>A plain <see cref="Rescale"/> here would let the alignment wrap and
    /// <c>CobolEdit.TryFormat</c> would then capacity-check the wrapped value, a no-op guard on exactly the
    /// magnitudes it exists to catch.</para></summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
    [GeneratedCodeCallable]
    public static Int128 RescaleChecked(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (!WideningFits(value, toScale - fromScale))
            throw CobolSizeError.AlignmentTruncation(toScale, mode);
        return Rescale(value, fromScale, toScale, mode);
    }

    // ── The unsigned wide lane: unsigned COMP-5 carriers are
    // ulong / UInt128, and the item owns its full container range (DOC-A.1-208). A value in
    // (Int128.MaxValue, 2^128) exists only in a 16-byte unsigned BinaryCapacity item; it enters generated code
    // as a UInt128-typed expression (the item's field read, or the HIGHEST-ALGEBRAIC fold literal §2023:15.43.4 RV2),
    // and the emitter routes it here by the operand's static carrier (NumX.U): the U-suffixed names are
    // deliberate, see FormatDisplayU's remark on the int-constant CS0121 ambiguity an overload pair causes.
    // The VALUE-preserving paths (store, display, compare) take the full range; the ARITHMETIC engine's
    // intermediate stays Int128 (documented, docs/conformance DOC-A.1-123), so an operand beyond it goes through
    // Widen, which raises the size-error condition rather than wrapping. ─────────────────────────────────────────

    /// <summary>Narrow an unsigned wide value into the native arithmetic intermediate (<see cref="Int128"/>,
    /// the documented §2023:8.8.1.3 native technique). A value beyond <see cref="Int128.MaxValue"/> cannot enter the
    /// intermediate: it raises the size-error condition (EC-SIZE-OVERFLOW; ON SIZE ERROR catches it, without the
    /// phrase it surfaces loud), never a silent two's-complement wrap to a negative operand.</summary>
    /// <param name="value">The content of an unsigned item.</param>
    [GeneratedCodeCallable]
    public static Int128 Widen(UInt128 value) =>
        value <= (UInt128)Int128.MaxValue
            ? (Int128)value
            : throw CobolSizeError.Overflow("operand " + value + " exceeds the native arithmetic intermediate range "
                + "(Int128 — the documented native technique, ISO §2023:8.8.1.3; WiseOwl COBOL's conformance statement, DOC-A.1-123)");

    /// <summary>The unsigned-wide twin of <see cref="WideningFits"/>: whether <paramref name="value"/> × 10^<paramref name="up"/>
    /// is representable in <see cref="UInt128"/>, the one test <see cref="FixedPointStore.TryStoreU"/>, <see cref="RescaleCheckedU"/> and
    /// <see cref="RescaleU"/> share.</summary>
    internal static bool WideningFitsU(UInt128 value, int up) =>
        up <= 0 || value == 0 || (up <= 38 && value <= UInt128.MaxValue / Pow10U(up));

    /// <summary>Compare two Int128-lane operands by algebraic VALUE at their own scales (ISO §2023:8.8.4.2.4):
    /// sign split, then the magnitude compare rides the unsigned overload's non-widening alignment trick.
    /// The reason this exists: aligning both sides to the common scale first would widen with an
    /// unchecked multiply, and at (max integer digits) + (max fraction digits) &gt; 38 the widened operand would wrap
    /// silently, so <c>IF BIGV &gt; SMLV</c> over a <c>PIC 9(24)</c> and a <c>PIC 9V9(15)</c>, two legal in-range
    /// items, would evaluate FALSE. A comparison has a defined answer for every pair of legal operands, so it must
    /// never widen at all.</summary>
    /// <param name="a">The first operand, unscaled: the digits without the decimal point.</param>
    /// <param name="aScale">The number of fraction digits of <paramref name="a"/>.</param>
    /// <param name="b">The second operand, unscaled: the digits without the decimal point.</param>
    /// <param name="bScale">The number of fraction digits of <paramref name="b"/>.</param>
    [GeneratedCodeCallable]
    public static int Compare(Int128 a, int aScale, Int128 b, int bScale)
    {
        if (a < 0 && b >= 0) return -1;
        if (a >= 0 && b < 0) return 1;
        int c = CompareU(a < 0 ? (UInt128)(-a) : (UInt128)a, aScale,
                         b < 0 ? (UInt128)(-b) : (UInt128)b, bScale);
        return a < 0 ? -c : c;
    }

    /// <summary>The <see cref="Rescale"/> sibling whose widening is overflow-checked: a value that cannot be
    /// represented at <paramref name="toScale"/> inside the Int128 intermediate raises the size-error condition
    /// (EC-SIZE-OVERFLOW) instead of wrapping, the exact carrier's boundary policy (a 39-digit
    /// intermediate is not a computable value, and a silent wrap would hand MIN a negative result over two positive
    /// arguments). Narrowing rounds exactly as <see cref="Rescale"/> does. Value-semantics consumers (intrinsic
    /// argument alignment, subscripts, comparisons that still align) ride this; the arithmetic store path keeps
    /// <see cref="Rescale"/>'s documented wrap-without-phrase determination (docs/conformance DOC-A.1-179).</summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
    [GeneratedCodeCallable]
    public static Int128 RescaleEscape(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        // The bound is the shared WideningFits predicate: written on the SIGNED value rather
        // than through Int128.Abs, which throws on Int128.MinValue, a value a 16-byte unsigned carrier's bits can deliver
        // here. One rule, one place: this arm, RescaleChecked and TryStore all
        // ask the same question and differ only in what they do with the answer.
        if (!WideningFits(value, toScale - fromScale))
            throw CobolSizeError.Overflow($"scale alignment to {toScale} fraction digits exceeds the Int128 "
                + "intermediate (ISO §2023:8.8.1 alignment at the D1 escape boundary — EC-SIZE-OVERFLOW)");
        return Rescale(value, fromScale, toScale, mode);
    }

    /// <summary>The store-semantics widening sibling of <see cref="RescaleEscape"/>: digits a ≤38-digit store
    /// could never use are dropped BEFORE the multiply (decimal high-order truncation, the same cap
    /// <c>CobolDec.ToUnscaled</c>'s widening arm applies), so a receiver-bound rescale composes with the
    /// store's own digit-capacity mod instead of wrapping in binary. Selection results landing in a known
    /// receiver ride this (a MOVE has §2023:14.9.25.4 GR6 truncation semantics, not raise semantics), as does the
    /// §2023:14.2.3 GR9/GR10 CALL-argument landing (<c>NumericLanding.Land</c>); the receiverless
    /// lane stays loud on <see cref="RescaleEscape"/>.
    /// <para>The cap test is the <c>keep</c> power-of-ten compare, not a digit-count loop: with
    /// <c>keep = max(0, 38 − shift)</c>, "<c>mag</c> has more than <c>keep</c> digits" IS
    /// <c>mag &gt;= 10^keep</c>, so the test is a table lookup and a compare on what is now a per-access ABI
    /// path (<c>CobolArgAdapt.Num</c>'s §2023:14.2.3 GR8 view re-lands on every reference to the formal).</para></summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
    [GeneratedCodeCallable]
    public static Int128 RescaleStoreCap(Int128 value, int fromScale, int toScale, CobolRounding mode)
    {
        if (toScale <= fromScale) return Rescale(value, fromScale, toScale, mode);
        if (mode == CobolRounding.Prohibited) return RescaleChecked(value, fromScale, toScale, mode);   // no low-order digits of a value rule 7 refuses
        int shift = toScale - fromScale;
        if (value == 0) return 0;
        bool neg = value < 0;
        // The magnitude is taken unsigned (Int128.Abs throws on Int128.MinValue, which this path can be handed:
        // a 16-byte unsigned carrier's top-half value can arrive as MinValue). A 39-digit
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

    /// <summary>The unsigned-wide lane of <see cref="RescaleStoreCap"/> (the <see cref="UInt128"/>
    /// carrier, a 16-byte unsigned COMP-5 item's full container value): the value rescaled to
    /// <paramref name="toScale"/> with <paramref name="mode"/>, keeping the low-order 38 digits as an
    /// <see cref="Int128"/>, every digit a numeric-edited receiver (at most 31 digit positions) can show, so the
    /// edit's own high-order truncation then applies exactly as it does to the native lane (the no-phrase store's
    /// DOC-A.1-70 disposition, and a MOVE's §2023:14.6.8 truncation). The value is never routed through
    /// <see cref="Widen"/>: a store carries the item's full container range, as <see cref="FixedPointStore.StoreU"/> does.
    /// A narrowing rounds the whole value first (the discarded digits decide the rounding); a widening reduces it to
    /// its low-order 38 digits, which fit the <see cref="Int128"/>, and hands it to <see cref="RescaleStoreCap"/>'s
    /// decimal high-order truncation. (Not <see cref="RescaleU"/>: its decade loop needs capacity × 10 ≤ 2^128, and
    /// 10^39 is past it.) Distinctly named, never an overload (see <see cref="FixedPointStore.StoreUOrRaise"/>).</summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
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
    /// Distinctly named, never an overload (see <see cref="FixedPointStore.StoreUOrRaise"/>).</summary>
    /// <param name="value">The value, unscaled: the digits without the decimal point.</param>
    /// <param name="fromScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="toScale">The number of fraction digits of the result.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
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
    /// <param name="a">The first operand, unscaled: the digits without the decimal point.</param>
    /// <param name="aScale">The number of fraction digits of <paramref name="a"/>.</param>
    /// <param name="b">The second operand, unscaled: the digits without the decimal point.</param>
    /// <param name="bScale">The number of fraction digits of <paramref name="b"/>.</param>
    [GeneratedCodeCallable]
    public static int CompareU(UInt128 a, int aScale, Int128 b, int bScale) =>
        b < 0 ? 1 : CompareU(a, aScale, (UInt128)b, bScale);

    /// <summary>The mirrored operand order (an Int128-lane left side against an unsigned wide right side).</summary>
    /// <param name="a">The first operand, unscaled: the digits without the decimal point.</param>
    /// <param name="aScale">The number of fraction digits of <paramref name="a"/>.</param>
    /// <param name="b">The second operand, unscaled: the digits without the decimal point.</param>
    /// <param name="bScale">The number of fraction digits of <paramref name="b"/>.</param>
    [GeneratedCodeCallable]
    public static int CompareU(Int128 a, int aScale, UInt128 b, int bScale) => -CompareU(b, bScale, a, aScale);

    /// <summary>Both sides unsigned wide: align the smaller-scale side up by a power of ten and compare. When the
    /// scale-up would overflow <see cref="UInt128"/>, that side's algebraic value strictly exceeds the other
    /// (which fits), no wider intermediate is needed.</summary>
    /// <param name="a">The first operand, unscaled: the digits without the decimal point.</param>
    /// <param name="aScale">The number of fraction digits of <paramref name="a"/>.</param>
    /// <param name="b">The second operand, unscaled: the digits without the decimal point.</param>
    /// <param name="bScale">The number of fraction digits of <paramref name="b"/>.</param>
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

    /// <summary>Rescale an unsigned wide unscaled value between fraction scales. Narrowing divides with the
    /// rounding <paramref name="mode"/> (the shared generic <see cref="RoundDiv{T}"/> kernel). Widening multiplies
    /// by 10^k; a product beyond <see cref="UInt128"/> reduces modulo the receiver's capacity
    /// (<paramref name="capacityModulus"/>) one decade at a time: the deterministic no-ON-SIZE-ERROR truncation,
    /// identical in effect to the in-range path followed by the caller's capacity reduction.</summary>
    internal static UInt128 RescaleU(UInt128 value, int fromScale, int toScale, CobolRounding mode, UInt128 capacityModulus)
    {
        if (toScale == fromScale || value == 0) return value;
        if (toScale < fromScale) return Narrowed(value, fromScale - toScale, mode);
        int k = toScale - fromScale;
        if (WideningFitsU(value, k)) return value * Pow10U(k);
        // The exact product exceeds UInt128: reduce modulo the receiver's capacity one decade at a time (each
        // step's operand stays below capacity × 10 ≤ 2^128); modulus 2^128 arrives encoded as 0, where the
        // unchecked multiply is the reduction.
        UInt128 r = capacityModulus == 0 ? value : value % capacityModulus;
        for (int i = 0; i < k; i++)
            r = capacityModulus == 0 ? unchecked(r * 10) : (r * 10) % capacityModulus;
        return r;
    }

    /// <summary>10^n as a <see cref="UInt128"/> (n in 0..38, every capacity bound below 2^128).</summary>
    internal static UInt128 Pow10U(int n) => (UInt128)Pow10Wide(n);

    /// <summary>True when rescaling <paramref name="value"/> from <paramref name="fromScale"/> to a smaller
    /// <paramref name="toScale"/> would drop a nonzero fraction (an inexact transfer).</summary>
    internal static bool IsInexactAtScale(Int128 value, int fromScale, int toScale) =>
        toScale < fromScale && (fromScale - toScale > MaxPlaces ? value != 0 : value % Pow10Wide(fromScale - toScale) != 0);

    /// <inheritdoc cref="IsInexactAtScale(Int128, int, int)"/>
    internal static bool IsInexactAtScale(UInt128 value, int fromScale, int toScale) =>
        toScale < fromScale && (fromScale - toScale > MaxPlaces ? value != 0 : value % Pow10U(fromScale - toScale) != 0);

    // ── The ORDINAL-POSITION integrality rule (ISO §2023:8.4.2.3.4 GR1b · §2023:8.4.3.3.4 GR5)c)) ──────
    // A subscript and a reference-modifier leftmost-position/length are the VALUE of an arithmetic expression, and
    // both clauses make a non-integer value an exception condition rather than a truncation. A WiseOwl COBOL numeric
    // item stores unscaled (PIC 9V9 VALUE 2.0 is the field 20L, scale 1), so the value question and the storage
    // question are different questions: reading the storage as an occurrence number is how a store would index
    // occurrence 20 for the subscript 2.0. These two helpers are the one place that difference is resolved; the
    // two positions differ only in which Table 13 condition they name (EC-BOUND-SUBSCRIPT vs EC-BOUND-REF-MOD),
    // which is why the wrappers live with their position (CobolPosition<PositionUse.Subscript>.Read / CobolPosition<PositionUse.RefMod>.Read) and the
    // arithmetic lives here.

    /// <summary>True when <paramref name="unscaled"/> at <paramref name="scale"/> carries a nonzero fraction:
    /// i.e. the ordinal position it denotes is not an integer (ISO §2023:8.4.2.3.4 GR1b / §2023:8.4.3.3.4 GR5)c)).
    /// A scale of zero is the ordinary integer item and can never be fractional.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    public static bool HasFraction(Int128 unscaled, int scale) =>
        scale > 0 && unscaled % Pow10Wide(scale) != 0;

    /// <summary>The integer ordinal position <paramref name="unscaled"/> at <paramref name="scale"/> denotes:
    /// the value, de-scaled, truncating toward zero. The caller has already raised its position's exception
    /// condition for a fractional value (<see cref="HasFraction(Int128, int)"/>); with that condition's checking OFF the
    /// truncated position is the lenient continue, matching the surrounding out-of-range scratch policy.
    /// <para>A negative scale is a trailing-P item (<c>PIC 9P</c> stores <c>2</c> for the value 20, the signed
    /// scale of <see cref="NumProfile.FractionDigits"/>), whose value is the stored digits times 10^|scale|; reading
    /// the storage instead would position occurrence 2 for the subscript 20. A
    /// product past <c>long</c>'s range saturates by sign, as <see cref="Position(Int128)"/> does.</para></summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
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

    /// <summary>The <see cref="PositionOf(Int128, int)"/> twin for an unsigned-wide value (a 16-byte unsigned
    /// COMP-5 item's [0, 2^128) range): truncated toward zero and saturated to <c>long</c>, never
    /// wrapped, since the <c>(Int128)</c> cast of a value at or above 2^127 is negative, and a huge unsigned
    /// interval or position would read as "less than one". A positive scale divides (exact);
    /// a negative scale multiplies by 10^|scale| and saturates once the product leaves the <c>long</c> range.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    public static long PositionOf(UInt128 unscaled, int scale)
    {
        if (scale > 0) return Position(unscaled / Pow10U(scale));
        if (scale == 0 || unscaled == 0) return Position(unscaled);
        // |unscaled| ≤ long.MaxValue and at most 18 places keep the product inside UInt128; beyond either bound
        // the value is past every table's range, so it saturates.
        return -scale <= 18 && unscaled <= (UInt128)long.MaxValue ? Position(unscaled * Pow10U(-scale)) : long.MaxValue;
    }

    /// <summary>The one narrowing of a wide position value to the <c>long</c> every table/ref-mod accessor
    /// takes, and it saturates rather than wraps. ISO §2023:8.4.2.3.4 GR2: "If the value of the subscript is not a
    /// positive integer or is less than one or is greater than the highest permissible occurrence number, the
    /// EC-BOUND-SUBSCRIPT exception condition is set to exist": so an out-of-range position must stay
    /// out of range on the way in. A plain <c>(long)</c> cast is the opposite: it wraps, and a wrapped value can
    /// land back inside 1..n, converting a condition the standard requires to be detected into a silent wrong
    /// answer. Reachable from every wide carrier: a &gt;18-digit
    /// item, an unsigned BINARY-CAPACITY container, and an alphanumeric image decoded by
    /// <see cref="NumericText.FromAlphanumeric"/>, which returns up to 38 digits.</summary>
    /// <param name="value">The integer to narrow.</param>
    [GeneratedCodeCallable]
    public static long Position(Int128 value) =>
        value > long.MaxValue ? long.MaxValue : value < long.MinValue ? long.MinValue : (long)value;

    /// <inheritdoc cref="Position(Int128)"/>
    [GeneratedCodeCallable]
    public static long Position(UInt128 value) =>
        value > (UInt128)long.MaxValue ? long.MaxValue : (long)value;

    // ── The position of an expression, on the carrier the expression evaluated on ─────────────
    // A subscript or reference-modifier bound that is an arithmetic expression (or a floating-point item) is
    // evaluated once, as a statement pre-operation, and these intakes ask the integrality question of the value the
    // native or standard intermediate holds (docs/conformance DOC-A.1-124) before anything stores it. The
    // scaled carrier needs no new intake (HasFraction / PositionOf above); the SDIDI and binary64 carriers are below.

    /// <summary>True when the binary64 value has a nonzero fraction: a finite value is an integer exactly when it
    /// equals its own truncation (COMP-2 <c>2.0</c> is, <c>2 + 1.0E-10</c> is not). ±∞ and NaN are not fractional,
    /// they are out of every range, which each consumer's range test answers. The one binary64 integrality
    /// predicate: the §2023:15.3 type-6 intrinsic intake and the two position intakes ask it.</summary>
    /// <param name="value">The value of the position.</param>
    public static bool HasFraction(double value) => double.IsFinite(value) && value != Math.Truncate(value);

    /// <summary>The integer ordinal position an SDIDI value denotes, truncated toward zero and saturated to
    /// <c>long</c> (<see cref="Position(Int128)"/>'s reason: an out-of-range position must stay out of range). The
    /// caller has already raised its position's condition for a fractional value (<see cref="CobolDec.HasFraction"/>).
    /// A magnitude past the <c>long</c> range (which the Int128 truncation could not even form for a large exponent)
    /// saturates by sign before it is truncated.</summary>
    /// <param name="value">The value of the position.</param>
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
    /// <param name="value">The value of the position.</param>
    public static long PositionOf(double value) =>
        double.IsNaN(value) ? 0
        : value >= 9.2e18 ? long.MaxValue
        : value <= -9.2e18 ? long.MinValue
        : (long)Math.Truncate(value);

    // ── The position of an expression, at the capacity of the 38-digit segment temporary ────────
    // The statement pre-operation that materializes a subscript expression stores its integer position into a
    // compiler temporary (BoundPositionValue). The temporary holds up to 38 digits, so the position it carries is
    // the exact integer for every value a native intermediate can form, so the subscript read
    // (CobolPosition<PositionUse.Subscript>.Read) names the true value in
    // EC-BOUND-SUBSCRIPT's detail. A value past the temporary's capacity saturates to it by sign: it is still out of
    // every table's range (§2023:8.4.2.3.4 GR2), and a store that wrapped it modulo 10^38 could land it back inside.

    /// <summary>The largest magnitude the 38-digit position temporary holds: 10^38 − 1.</summary>
    private static Int128 PositionTempMax => Pow10Wide(38) - 1;

    private static Int128 ClampToTemp(Int128 value) =>
        value > PositionTempMax ? PositionTempMax : value < -PositionTempMax ? -PositionTempMax : value;

    /// <summary>The integer <paramref name="unscaled"/> at <paramref name="scale"/> denotes, truncated toward zero
    /// and saturated to the 38-digit position temporary. The caller has already raised its position's condition for
    /// a fractional value (<see cref="HasFraction(Int128, int)"/>). A negative scale is a trailing-P value, its
    /// storage times 10^|scale| (<see cref="PositionOf(Int128, int)"/>'s reading).</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    public static Int128 PositionOfWide(Int128 unscaled, int scale)
    {
        if (scale >= 0) return ClampToTemp(scale == 0 ? unscaled : unscaled / Pow10Wide(scale));
        if (unscaled == 0) return 0;
        // |unscaled| ≥ 1 and at most 37 places keep the product inside Int128; beyond either bound the value is
        // past the temporary's capacity, so it saturates by sign.
        if (-scale > 37 || DecUnscaled.UAbs(unscaled) > (UInt128)(PositionTempMax / Pow10Wide(-scale))) return unscaled > 0 ? PositionTempMax : -PositionTempMax;
        return unscaled * Pow10Wide(-scale);
    }

    /// <summary><see cref="PositionOfWide(Int128, int)"/> for an SDIDI value, which is an unscaled significand at a
    /// scale (<c>Sig × 10^Exp</c>): the same exact saturation, never a binary64 approximation of the magnitude, the
    /// double nearest 10^38 is 99999999999999997748809823456034029568, below it, so a pre-check written at 1e38
    /// would saturate values the temporary holds exactly. An exponent more than 38 places below the
    /// point leaves no integer digit of an Int128 significand.</summary>
    /// <param name="value">The value of the position.</param>
    public static Int128 PositionOfWide(CobolDec value) =>
        value.Exp < -38 ? 0 : PositionOfWide(value.Sig, -value.Exp);

    /// <summary>The magnitude below which a binary64 value converts to <c>Int128</c> (whose range ends near
    /// 1.7014e38). It guards only that conversion; the temporary's capacity, 10^38 − 1, is <see cref="ClampToTemp"/>'s,
    /// applied to the exact converted value (a pre-check at 1e38 would saturate values the temporary holds).</summary>
    private const double Int128Safe = 1.7e38;

    /// <summary><see cref="PositionOfWide(Int128, int)"/> for a binary64 value; NaN denotes no position and reads as
    /// 0, as <see cref="PositionOf(double)"/> reads it.</summary>
    /// <param name="value">The value of the position.</param>
    public static Int128 PositionOfWide(double value) =>
        double.IsNaN(value) ? 0
        : value >= Int128Safe ? PositionTempMax
        : value <= -Int128Safe ? -PositionTempMax
        : ClampToTemp((Int128)Math.Truncate(value));

    /// <summary>The <see cref="Position(Int128)"/> narrowing to an <c>int</c>, for the consumers whose host
    /// parameter is an <c>int</c>: a reference-modifier position or length, a GO TO … DEPENDING selector, an
    /// ADVANCING or LINAGE line count, an OCCURS DEPENDING current count. The same rule, the same
    /// reason: those consumers must not take a bare <c>(int)(…)</c> of the integer landing, because a C# cast wraps,
    /// <c>GO TO P1 P2 DEPENDING ON G</c> with <c>G = 4294967297</c> would go to P1 where ISO §2023:14.9.17.4 GR2 transfers
    /// nowhere, and a leftmost position of 4294967297 would read position 1 where §2023:8.4.3.3.4 GR5c raises
    /// EC-BOUND-REF-MOD. Saturation is the out-of-range answer at every one of them, because every range they
    /// test lies strictly inside the carrier: no item, record, page or table in this implementation has
    /// <c>int.MaxValue</c> positions, so a saturated value is still out of range; and the sign survives, so a
    /// negative value stays negative. A VALUE a consumer keeps (an ADVANCING count) is bounded at the carrier:
    /// docs/conformance/3 "Integer operands and host carriers" documents it.</summary>
    /// <param name="value">The integer to narrow.</param>
    [GeneratedCodeCallable]
    public static int Position32(Int128 value) => int.CreateSaturating(value);

    /// <summary>A COBOL integer literal's value, for the emitter to fold a literal through <see cref="Position(Int128)"/>
    /// / <see cref="Position32"/> at compile time, so a literal and a data item holding the same value can never
    /// narrow differently. A fixed-point literal has at most 31 digits (ISO §2023:8.3.3.3.2) and 10^31 &lt; 2^127, so
    /// every legal integer literal is exact here. A function's value folded to a literal can be past the carrier
    /// (<c>HIGHEST-ALGEBRAIC</c> of a 16-byte unsigned item is 2^128 - 1) and saturates at it, as both narrowings do.</summary>
    /// <param name="literal">The literal: an optional sign and its digits.</param>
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

    /// <summary><see cref="HasFraction(Int128, int)"/> for an unsigned-wide value.</summary>
    internal static bool HasFraction(UInt128 unscaled, int scale) =>
        scale > 0 && unscaled % Pow10U(scale) != 0;

    /// <summary>The guard digits a nested native quotient carries past its precision: rounding happens
    /// once, at the final transfer, so a nested quotient keeps fraction headroom for the operations above it. 14
    /// gives about the 28 significant digits of a decimal accumulator, which the golden corpus encodes.</summary>
    public const int NestedQuotientGuardDigits = 14;

    /// <summary>The one rule for the working scale of a nested native quotient, on every lane (docs/conformance DOC-A.1-123): the quotient is truncated at
    /// <c>max(receiver scale, precision) + </c><see cref="NestedQuotientGuardDigits"/>, where <paramref name="precision"/> is
    /// the fraction digits the quotient's operands carry (the larger of the two), never the guard digits an earlier quotient
    /// added, so the scale is the same at every depth of the expression. The compiler applies it at compile time wherever it
    /// knows the operands' precision (the scaled <see cref="Divide"/>, <c>CobolWide.DivTruncated</c>,
    /// <c>CobolDec.DivTruncatedToOdd</c>), and <see cref="CobolDecWithPrecision.DivTruncatedToOdd"/> applies it at run time
    /// to an operand whose precision only the run time knows (a NUMVAL value, a power, a function's result: the places it
    /// is held at, written or formed, <see cref="CobolDec.FractionDigits"/>): `NUMVAL ("0.000000000000001")` has 15
    /// fraction digits, so its half is never truncated to zero at a scale chosen without them. <paramref name="receiverScale"/> is 0 for a receiver-less expression (a relation).</summary>
    /// <param name="receiverScale">The number of fraction digits of the item the whole expression goes to, 0 when there is
    /// none.</param>
    /// <param name="precision">The largest number of fraction digits the operands of the division carry.</param>
    public static int NestedQuotientScale(int receiverScale, int precision) =>
        Math.Max(receiverScale, precision) + NestedQuotientGuardDigits;

    /// <summary>
    /// Divide two fixed-point operands and return the quotient as an unscaled integer at <paramref name="resultScale"/>
    /// fractional digits, rounding with <paramref name="mode"/>. Operands are given as unscaled integers with their
    /// own scales (<c>a/10^aScale ÷ b/10^bScale</c> rendered at <paramref name="resultScale"/>). The radix alignment
    /// (<c>a × 10^exp</c>) runs in <see cref="Int128"/>, an 18-significant-digit dividend scaled by the receiver's
    /// fraction digits exceeds the long range MID-computation even though the quotient fits (ISO §2023:8.8.1: arithmetic
    /// operates on the algebraic values; intermediate width is the implementor's problem, not the program's), and an
    /// alignment that would leave Int128 is formed on the SDIDI instead (see the body).
    /// <para>A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/>, §2023:14.7.5 case 2, checked or not: the
    /// condition exists either way, and checking decides only its disposition (the SIZE ERROR phrase, an EC-SIZE
    /// declarative or PERFORM WHEN, else abnormal termination, docs/conformance DOC-A.1-70's determination for the
    /// unchecked §2023:14.6.13.1.3 GR8 case).</para>
    /// </summary>
    /// <param name="a">The dividend, unscaled: the digits without the decimal point.</param>
    /// <param name="aScale">The number of fraction digits of <paramref name="a"/>.</param>
    /// <param name="b">The divisor, unscaled: the digits without the decimal point.</param>
    /// <param name="bScale">The number of fraction digits of <paramref name="b"/>.</param>
    /// <param name="resultScale">The number of fraction digits of the quotient.</param>
    /// <param name="mode">The rounding of the digits that are dropped.</param>
    [GeneratedCodeCallable]
    public static Int128 Divide(Int128 a, int aScale, Int128 b, int bScale, int resultScale, CobolRounding mode)
    {
        if (b == 0) throw CobolSizeError.ZeroDivide();
        int exp = bScale + resultScale - aScale;     // quotient_unscaled = round(a × 10^exp / b)
        // the radix alignment never wraps (the DIVIDE sibling of the product's rule). The alignment multiplies the
        // dividend (or the divisor) by 10^|exp|, and a 31-digit dividend scaled by a receiver's fraction digits is
        // past Int128 although the quotient is not: `PIC 9(10)` over a `PIC 9V9(20)` divisor into
        // `PIC 9(10)V9(10)` needs 1.2e9 × 10^30. An unchecked multiply would wrap modulo 2^128 and the quotient of the
        // wrapped value would be stored silently. When the alignment fits the carrier (every ordinary shape) it is the
        // plain Int128 divide; when it does not, the quotient is formed on the SDIDI, which owns its exponent
        // (the same carrier a product past 38 digits takes, NumericRenderer.Multiply): 34 significant digits by
        // round-to-odd (CobolDec.DivToOdd, an inexact quotient keeps an odd last digit, so the one rounding to the
        // result scale below, in any mode, equals rounding the exact quotient; a receiver holds ≤ 31 digit positions,
        // far inside the 34). A quotient the carrier cannot hold at that scale is the §2023:14.7.5 case-5 size error, never
        // a wrapped digit string.
        if (a == 0) return 0;                        // 0 ÷ b at any scale (b ≠ 0, checked above)
        bool fits = exp >= 0 ? WideningFits(a, exp) : WideningFits(b, -exp);
        // A dividend that scales up past the carrier: the exact quotient is formed on the 256-bit numerator and rounded
        // once by its true remainder (DecUnscaled.QuotientAtScale), so a receiver that holds more than the SDIDI's 34 digits
        // (a 16-byte COMP-5 item, 38) still gets every digit. Only a scale-down
        // alignment (a divisor scaled past the carrier, whose quotient is below one unit of the carrier's own range) or
        // an exponent past 10^38 takes the SDIDI.
        if (!fits)
        {
            if (exp is >= 0 and <= 38) return DecUnscaled.QuotientAtScale(a, b, exp, mode);
            // ROUNDED MODE IS PROHIBITED asks the exact quotient (§2023:14.7.4.3 GR7), which the SDIDI's 34 digits below
            // may not show: a scale-down alignment leaves the whole (nonzero) dividend as the remainder, and past 10^38
            // the 256-bit remainder answers.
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
    /// per a COBOL ROUNDED mode: the kernel for scale reduction. Generic over the integer carrier so the
    /// <see cref="Int128"/> lane and the unsigned-wide <see cref="UInt128"/> lane round by the one
    /// implementation rather than a hand-synced copy (the negative-value arms are simply unreachable for an
    /// unsigned carrier), and <see cref="System.Numerics.BigInteger"/> for exact values past the 256-bit form and
    /// binary64 ratios (<c>CobolBig</c>) and the floating-point edit. <paramref name="divisor"/> is positive.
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

    /// <summary>The landing of a quotient formed on UNSIGNED magnitudes rounds the
    /// truncated magnitude <paramref name="q"/> once by its true remainder (<see cref="RoundingRule"/>) and returns it
    /// as an <see cref="Int128"/> with the sign applied. Signs are applied after the magnitude arithmetic because the
    /// magnitude of <c>Int128.MinValue</c> is 2^127, which no <see cref="Int128"/> holds: negating the signed value leaves
    /// it negative, so <c>Int128.MinValue ÷ −3</c> would come out negative and <c>Int128.MinValue ÷ −1</c> would come out
    /// <c>Int128.MinValue</c>. The one value only a negative quotient can hold is that 2^127; any other quotient past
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

    /// <summary><see cref="Divide"/>'s aligned division when either operand is <c>Int128.MinValue</c>: the one signed
    /// value whose magnitude has no signed twin, so the sign-normalising negation <c>RoundDiv</c> needs is not total.</summary>
    private static Int128 DivideByMagnitude(Int128 num, Int128 den, CobolRounding mode)
    {
        UInt128 n = DecUnscaled.UAbs(num), d = DecUnscaled.UAbs(den);
        return LandQuotient(n / d, n % d, d, (num < 0) ^ (den < 0), mode);
    }

    /// <summary>10^n as an <see cref="Int128"/> (n in 0..38, the wide intermediate range),
    /// a name-stable wrapper over the one <see cref="Pow10"/> table.
    /// Internal: <see cref="CobolEdit.TryFormat"/> uses it for the edited-receiver digit-capacity bound.</summary>
    internal static Int128 Pow10Wide(int n) => Pow10.AsWide(n);
}
