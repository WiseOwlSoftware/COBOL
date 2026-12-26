// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The STANDARD-DECIMAL intermediate data item (SDIDI, ISO §2023:8.8.1.5): an abstract signed decimal floating-point
/// temporary — value = <see cref="Sig"/> × 10^<see cref="Exp"/> — whose results are equivalent to IEC 60559:2020
/// decimal128 (34 significant decimal digits). Every operation computes the EXACT result (a 256-bit scratch for
/// products/quotients) and rounds ONCE to 34 significant digits with the program's INTERMEDIATE ROUNDING mode
/// (§2023:11.9.11: default NEAREST-AWAY-FROM-ZERO; NEAREST-EVEN; TRUNCATION; PROHIBITED ⇒ EC-SIZE-TRUNCATION when
/// inexact — surfaced as <see cref="CobolSizeError"/> until the EC model lands). Fixed-point operands (≤31
/// digits) convert EXACTLY — no rounding on entry. The final transfer into a receiver applies the statement's
/// ROUNDED mode (§2023:14.7 NOTE 1: ROUNDED governs only that transfer).
/// <para>The 256÷128 division uses a simple shift-subtract loop — exact and bounded (≤256 iterations); division
/// is rare enough in COBOL flows that clarity wins until profiling says otherwise (commercial-bar note).</para>
/// </summary>
[GeneratedCodeCallable]
public readonly record struct CobolDec([property: GeneratedCodeCallable] Int128 Sig, int Exp)
{
    /// <summary>⛔ THE QUIET NaN, the state of an SDIDI that is no value. §2014:8.8.1.5.1 (§2023:8.8.1.5.2) makes an SDIDI's results and
    /// exception conditions the ones its operands would give "in decimal128 format", and a decimal128 quiet NaN takes part in every
    /// operation with a quiet NaN as the result and no exception: so <c>COMPUTE R = J + 1</c> over a FLOAT-LONG J holding one stores a
    /// NaN in a floating-point R and meets no size error (§2014:14.7.4 and §2023:14.7.5 list none). It is made only by the conversion of
    /// a binary64 NaN (<see cref="FromBinary64"/>, <see cref="FromApproximation"/>), by an operation over one, and by an invalid operation
    /// over infinities (<see cref="InvalidOperation"/>); the signaling NaN is decided at the conversion (<see cref="CobolFloat.SignalInvalid"/>) and never reaches this type.
    /// <para>Its significand is zero, so a landing in an item that can hold no NaN - a fixed-point or numeric-edited one - stores
    /// ZERO, the disposition of a non-finite binary64 there (docs/conformance/7/DOC-A.1-70.md); its exponent is outside the decimal128
    /// range, so no operation forms it by accident (<see cref="Zero"/> clamps).</para></summary>
    internal static readonly CobolDec NaN = new(0, NaNExp);

    /// <summary>Is this the quiet <see cref="NaN"/>?</summary>
    internal bool IsNaN => Sig == 0 && Exp == NaNExp;

    /// <summary>⛔ THE INFINITY OF A STANDARD-DECIMAL INTERMEDIATE DATA ITEM: what the conversion of an infinite operand gives
    /// (<see cref="FromBinary64"/>, <see cref="FromApproximation"/>). The "128-bit basic decimal interchange format" an SDIDI represents
    /// (§2014:8.8.1.5.1, §2023:8.8.1.5.2) holds the two infinities, so the value of an infinite operand is not too large "to be contained in
    /// an item in decimal128 format" and its conversion meets no size error. The operations over it are ISO/IEC 60559's (§2014:8.8.1.5.2,
    /// §2023:8.8.1.5.3), with the exception conditions "that would be encountered had the operands been in decimal128 format".
    /// <para>It is ±1 at an exponent past every finite value's, so its sign, its order, its negation and its integer part are the ones
    /// the ordinary members give. A fixed-point landing stores ZERO, the disposition of a non-finite binary64 there
    /// (docs/conformance/7/DOC-A.1-70.md), and is a size error where one is tested; so is a floating-point edited store, whose picture has at
    /// most four exponent digits (§2023:13.18.40.4 GR13 b).</para></summary>
    private static CobolDec SdidiInfinity(double infinity) => new(infinity < 0 ? -1 : 1, SdidiInfinityExp);

    /// <summary>⛔ THE INFINITY A NATIVE EXPRESSION CARRIES. A selection returns "the content of the argument"
    /// (§2023:15.59.4 RV1), so <c>FUNCTION MAX (I W)</c> over an infinite floating-point I is that infinity to whatever reads it: a sign
    /// condition, INTEGER, SQRT, EXP, an operation. It enters this type from the native lane alone (<see cref="OfNative"/>,
    /// <see cref="FromNativeApproximation"/>), and has every rule of <see cref="SdidiInfinity"/> but one: an invalid operation over it is no
    /// exception condition (<see cref="InvalidOperation"/>). The value carries that difference, so neither an operation nor a function's
    /// body asks for the arithmetic mode.</summary>
    internal static CobolDec Infinite(double infinity) => new(infinity < 0 ? -1 : 1, InfinityExp);

    /// <summary>Is this an infinity (<see cref="SdidiInfinity"/>, <see cref="Infinite"/>)?</summary>
    internal bool IsInfinite => Exp is InfinityExp or SdidiInfinityExp;

    /// <summary>Is this the <see cref="NaN"/> or an infinity?</summary>
    internal bool IsNonFinite => IsInfinite || IsNaN;

    /// <summary>A binary64 of the native lane as the SDIDI lane carries it: an infinity as the native one (<see cref="Infinite"/>), any other
    /// value by the one conversion (<see cref="FromBinary64"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolDec OfNative(double d, CobolRounding mode) => double.IsInfinity(d) ? Infinite(d) : FromBinary64(d, mode);

    private const int InfinityExp = 100_000;

    private const int SdidiInfinityExp = 2 * InfinityExp;

    /// <summary>⛔ THE INVALID OPERATION, the one place it is decided: infinity - infinity, infinity * 0 and infinity / infinity are the
    /// combinations of operands, each valid alone, that signal "an 'invalid operation' state" (§2014:8.8.1.5, §2023:8.8.1.5.1), so
    /// EC-DATA-INCOMPATIBLE exists. It is no size error (§2014:14.7.4 and §2023:14.7.5 name none), so a SIZE ERROR phrase does not take it.
    /// With checking for it off the statement goes on with the quiet NaN such an operation gives. That sentence is standard-decimal
    /// arithmetic's: under native arithmetic the method of evaluation is the implementor's (§2023:8.8.1.3), and the result is the quiet NaN
    /// alone. A zero divisor is specified otherwise (§2023:14.7.5 case 2), whatever the dividend.</summary>
    private static CobolDec InvalidOperation(CobolDec a, CobolDec b)
    {
        if (a.Exp == SdidiInfinityExp || b.Exp == SdidiInfinityExp)
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible, "an invalid operation over an infinite operand (infinity - infinity, infinity * 0 or "
                + "infinity / infinity) in standard-decimal arithmetic (ISO §2023:8.8.1.5.1)");
        return NaN;
    }

    /// <summary>Is the value zero (a <see cref="NaN"/> is not)?</summary>
    internal bool IsZero => Sig == 0 && !IsNaN;

    private const int NaNExp = MinExp - 1000;

    /// <summary>Lift a fixed-point operand (unscaled value + scale) into SDIDI form — EXACT, with no rounding and no
    /// range check: the value is carried as given. ⛔ A caller passes only an operand whose unscaled magnitude is
    /// known to be at most 34 digits (a literal, a ≤31-digit item, a count), or one that wants the exact wide carrier
    /// on purpose (the native lane's round-to-odd bodies). A STANDARD-DECIMAL operand that may hold more digits — a
    /// 16-byte binary container owns 39 (a 16-byte COMP-5 item's full container, DOC-A.1-208; DOC-A.1-123) —
    /// is converted by <see cref="FromParsed"/> /
    /// <see cref="FromUnsigned"/>, because §2023:8.8.1.5.2 GR1 ROUNDS it to the SDIDI's 34 digits.</summary>
    [GeneratedCodeCallable]
    public static CobolDec From(Int128 unscaled, int scale) => new(unscaled, -scale);

    /// <summary>The ONE standard-decimal OPERAND conversion for a significand that may exceed the SDIDI's 34 digits:
    /// the value significand × 10^<paramref name="exp"/> — an exactly-parsed decimal (a NUMVAL-F argument,
    /// §2023:15.69.4 RV3), a floating-point literal, or a signed binary container of up to 39 digits
    /// — lifted through the ONE rounding funnel. ISO §2023:8.8.1.5.2 GR1: "If the operand value cannot be
    /// expressed exactly in an SDIDI, the value is rounded according to the rules in 11.9.11, INTERMEDIATE ROUNDING
    /// clause". A ≤34-digit significand passes exactly (no rounding); a wider one rounds ONCE under
    /// <paramref name="mode"/> (PROHIBITED ⇒ EC-SIZE-TRUNCATION, §2023:11.9.11.2 GR3d). The §2023:8.8.1.5.2 GR2 range check
    /// applies, which <see cref="From"/> may skip only because a fixed-point operand can never leave the decimal128
    /// range — a 4-digit E-exponent can (10^9999 ⇒ EC-SIZE-OVERFLOW; 10^-9999 rounds onto the 10^-6176 subnormal
    /// quantum under <paramref name="mode"/> and, at zero, EC-SIZE-UNDERFLOW). <c>Int128.MinValue</c> is a legal
    /// significand (its magnitude is read through <see cref="DecUnscaled.UAbs"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolDec FromParsed(Int128 sig, int exp, CobolRounding mode) => Round34(sig, exp, sticky: false, mode);

    /// <summary>The unsigned twin of <see cref="FromParsed"/> for a fixed-point operand (scale
    /// <paramref name="scale"/>) held in a 16-byte UNSIGNED binary container, whose range [0, 2^128) exceeds the
    /// signed <see cref="Int128"/> the other lift takes: §2023:8.8.1.5.2 GR1 rounds it to 34 digits under
    /// <paramref name="mode"/> exactly as it does a signed one.</summary>
    [GeneratedCodeCallable]
    public static CobolDec FromUnsigned(UInt128 magnitude, int scale, CobolRounding mode) =>
        Round34Wide(0, magnitude, negative: false, -scale, mode);

    /// <summary>FUNCTION E under a standard arithmetic mode — the EXACT §2023:15.27.3 RV3 value
    /// (2.718281828459045235360287471352662, the full 34-digit SDIDI significand; kb/Work R18). The compiler
    /// folds FUNCTION E to THIS constant and evaluates EXP's §2023:15.34.4 equivalent arithmetic expression
    /// (FUNCTION E ** argument-1) over it, so the function and its hand-written EAE agree by construction
    /// (§2023:15.4.1 r1).</summary>
    [GeneratedCodeCallable]
    public static readonly CobolDec E = new(Int128.Parse("2718281828459045235360287471352662", System.Globalization.CultureInfo.InvariantCulture), -33);

    /// <summary>FUNCTION PI under a standard arithmetic mode — the EXACT §2023:15.73.3 RV3 value
    /// (3.141592653589793238462643383279503; kb/Work R18 — the E sibling, same rule shape).</summary>
    [GeneratedCodeCallable]
    public static readonly CobolDec Pi = new(Int128.Parse("3141592653589793238462643383279503", System.Globalization.CultureInfo.InvariantCulture), -33);

    /// <summary>⛔ THE ONE LIFT OF A FLOATING-POINT DATA ITEM'S VALUE INTO THE SDIDI — the ISO §2023:8.8.1.5.1
    /// implementor-defined conversion of a float-short / float-long / float-extended item, defined here as the
    /// binary64's EXACT algebraic value rounded ONCE to the SDIDI's 34 significant digits under
    /// <paramref name="mode"/> — the INTERMEDIATE ROUNDING mode, because §2023:8.8.1.5.2 GR1 says an operand value that "cannot be
    /// expressed exactly in an SDIDI" is "rounded according to the rules in 11.9.11" and a binary64 is exactly the case
    /// (NOTE 3 of that clause names it). A double is ±man·2^exp and therefore ALWAYS a terminating decimal (at most 767
    /// significant digits), so "the operand value" is never in doubt: a COMP-2 holding 0.1 is
    /// 0.1000000000000000055511151231257827021181583404541015625 and enters as 0.1000000000000000055511151231257827
    /// (NEAREST-AWAY-FROM-ZERO); a value of 34 digits or fewer — 0.5, 0.25, every integer below 10^34 — enters unchanged;
    /// and under PROHIBITED an inexact one is EC-SIZE-TRUNCATION (§2023:11.9.11.2 GR3d), as for every other operand.
    /// This is the manner the program's other arithmetic reads a float item in — a MOVE and a native landing truncate or
    /// round the EXACT value at the receiver's scale (<see cref="CobolFloat.TryExactScaled"/>) — so
    /// <c>COMPUTE D = F</c>, <c>COMPUTE D = F + 0</c> and <c>MOVE F TO D</c> agree on one value. They used not to: a lone
    /// operand landed natively (the exact expansion) and an operand beside an operator converted through the shortest
    /// round-trip decimal, which put <c>.1000000000000000055</c> and <c>.1000000000000000000</c> in one receiver for the same
    /// item. An infinite operand is the SDIDI's infinity (<see cref="SdidiInfinity"/>), a NaN operand its quiet NaN (<see cref="NaN"/>).
    /// <para>The digits come from the runtime's EXACT formatter (<c>"E766"</c>: .NET renders every digit of the double, not
    /// a rounding of it). The first 38 become the significand (an <see cref="Int128"/> holds them), the rest only the
    /// sticky bit, and <see cref="Round34"/> — the funnel every other lift ends in — does the rounding, so ties, PROHIBITED
    /// and the range clamp are decided in ONE place.</para></summary>
    [GeneratedCodeCallable]
    public static CobolDec FromBinary64(double d, CobolRounding mode)
    {
        if (double.IsNaN(d)) return NaN;
        if (double.IsInfinity(d)) return SdidiInfinity(d);
        if (d == 0) return new CobolDec(0, 0);
        var (sig, exp, sticky) = ExactDigits(d);
        // An EXACT expansion is held at the fewest places that carry it (0.5 is 5 × 10^-1, 12345 is 12345 × 10^0): the
        // formatter's trailing zeros are padding, not places the value has, and the SDIDI's text image
        // (DISPLAY FUNCTION ABS (F)) and its precision (FractionDigits) read the exponent.
        if (!sticky) (sig, exp) = DecUnscaled.StripTrailingZeros(sig, exp, int.MaxValue);
        return Round34(sig, exp, sticky, mode);
    }

    /// <summary>A binary64's EXACT value as a ROUND-TO-ODD <see cref="Int128"/> significand of 38 digits:
    /// the first 38 digits of the expansion, made odd when anything nonzero was dropped, so a consumer that rounds to at
    /// most 36 digits itself, in any §2023:14.7.4.3 mode, and asks whether the value was exact (rule 7, PROHIBITED), sees the
    /// double's own value on the same side of every boundary: the lowering argument <see cref="FromWideToOdd"/> and
    /// <c>CobolEdit</c>'s unsigned-wide significand rest on. The floating-point numeric-edited store takes its sender
    /// here, because a mask holds at most 31 digits and its rounding is the receiver's, not the SDIDI's. NOT an SDIDI
    /// (it may hold more than 34 digits); an infinity is <see cref="Infinite"/>.
    /// A NaN is <see cref="NaN"/>.</summary>
    internal static CobolDec FromBinary64ToOdd(double d)
    {
        if (double.IsNaN(d)) return NaN;
        if (double.IsInfinity(d)) return Infinite(d);
        if (d == 0) return new CobolDec(0, 0);
        var (sig, exp, sticky) = ExactDigits(d);
        if (sticky && sig % 2 == 0) sig += sig < 0 ? -1 : 1;
        return new CobolDec(sig, exp);
    }

    /// <summary>An engine's approximation (a function's returned value, a non-integer power) under native arithmetic, as an operand and as
    /// the sending value of a floating-point numeric-edited store: its shortest round-trip decimal (<see cref="FromApproximation"/>),
    /// and an infinity as itself (<see cref="Infinite"/>), which is past every picture.</summary>
    [GeneratedCodeCallable]
    public static CobolDec FromNativeApproximation(double d) => double.IsInfinity(d) ? Infinite(d) : FromApproximation(d);

    /// <summary>The exact expansion of a finite nonzero binary64, split at <see cref="ExactKeptDigits"/> digits: the signed
    /// 38-digit significand, the power of ten of its last digit, and whether any digit below it is nonzero. The ONE reader
    /// of the runtime's exact formatter, so <see cref="FromBinary64"/> and <see cref="FromBinary64ToOdd"/> cannot
    /// disagree about the digits.</summary>
    private static (Int128 Sig, int Exp, bool Sticky) ExactDigits(double d)
    {
        Span<char> text = stackalloc char[ExactTextLength];
        if (!double.Abs(d).TryFormat(text, out int length, ExactFormat, System.Globalization.CultureInfo.InvariantCulture))
            throw new InvalidOperationException("a binary64's exact decimal expansion did not fit its buffer");
        text = text[..length];
        // d.ddd…E±xxx: the digits without their point, and the power of ten of the leading one.
        int e = text.IndexOf('E');
        int exp10 = int.Parse(text[(e + 1)..], System.Globalization.NumberStyles.AllowLeadingSign,
            System.Globalization.CultureInfo.InvariantCulture);
        Int128 sig = 0;
        bool sticky = false;
        int kept = 0;
        for (int i = 0; i < e; i++)
        {
            if (text[i] == '.') continue;
            if (kept < ExactKeptDigits) { sig = sig * 10 + (text[i] - '0'); kept++; }
            else sticky |= text[i] != '0';
        }
        return (d < 0 ? -sig : sig, exp10 - (ExactKeptDigits - 1), sticky);
    }

    /// <summary>The digits of a binary64's exact expansion that <see cref="FromBinary64"/> keeps as the significand: the
    /// most a signed 128-bit carrier always holds (10^38 &lt; 2^127), four past the SDIDI's 34, so the round digit and the
    /// tie test are in the significand and everything below it is one sticky bit.</summary>
    private const int ExactKeptDigits = 38;

    /// <summary>The exact formatter's precision: 766 digits after the leading one, 767 significant digits — the most any
    /// binary64 has, so the text is the value itself and never a rounding of it. Its length is the point, 767 digits and
    /// <c>E-324</c>, with room.</summary>
    private const string ExactFormat = "E766";

    private const int ExactTextLength = 780;

    /// <summary>Lift a binary64 that is an IMPLEMENTOR-DEFINED APPROXIMATION, not a data item's content — a §2023:15.4.1
    /// function's returned value (the prose family, the non-integer power, STANDARD-DEVIATION's root), which the standard
    /// leaves "implementor-defined" (§2023:15.4.1) and whose digits past the 17th are the approximation's noise: the SHORTEST
    /// ROUND-TRIP decimal of the IEEE value (.NET "R" — at most 17 significant digits, so it always fits the 34-digit
    /// significand and the conversion itself never rounds). It is what a reader of <c>FUNCTION SIN (1)</c> expects
    /// (0.8414709848078965, not the 34 digits of the double's binary expansion). A floating-point DATA ITEM is not an
    /// approximation: its operand value is its exact binary value, lifted by <see cref="FromBinary64"/>.
    /// The same non-finite rules as <see cref="FromBinary64"/>.</summary>
    [GeneratedCodeCallable]
    public static CobolDec FromApproximation(double d)
    {
        if (double.IsNaN(d)) return NaN;
        if (double.IsInfinity(d)) return SdidiInfinity(d);
        if (d == 0) return new CobolDec(0, 0);
        // "R" = the shortest decimal string that round-trips the double: [-]digits[.digits][E±dd]. Parsed
        // directly to (significand, power-of-ten) — no decimal intermediary (decimal is 28-digit/limited-range).
        string s = d.ToString("R", System.Globalization.CultureInfo.InvariantCulture);
        bool neg = s[0] == '-';
        int i = neg ? 1 : 0;
        Int128 sig = 0;
        int frac = 0, exp10 = 0;
        bool inFrac = false;
        for (; i < s.Length; i++)
        {
            char c = s[i];
            if (c == '.') { inFrac = true; continue; }
            if (c is 'E' or 'e')
            {
                exp10 = int.Parse(s[(i + 1)..], System.Globalization.CultureInfo.InvariantCulture);
                break;
            }
            sig = sig * 10 + (c - '0');
            if (inFrac) frac++;
        }
        return new CobolDec(neg ? -sig : sig, exp10 - frac);
    }

    /// <summary>True when the VALUE has a nonzero digit right of the decimal point — the SDIDI spelling of
    /// <see cref="CobolNum.HasFraction"/>, asked of the exact value (a trailing-zero significand is not a fraction:
    /// <c>10 × 10⁻¹</c> is the integer 1). An exponent more than 38 places below the point can divide a nonzero
    /// Int128 significand only when the significand is zero, so every nonzero such value is fractional.</summary>
    public bool HasFraction =>
        Sig != 0 && Exp < 0 && (-Exp > 38 || Sig % Pow10.AsWide(-Exp) != 0);

    /// <summary>The value truncated to an integer on the native Int128 carrier — the INTERMEDIATE landing at scale 0
    /// (a magnitude past the carrier is EC-SIZE-OVERFLOW, A.1 item 179), for a consumer that has already decided
    /// the value is an integer (<see cref="HasFraction"/>) or that truncation is the documented continue.</summary>
    public Int128 TruncatedInteger() => ToUnscaledIntermediate(0, CobolRounding.Truncation);

    /// <summary>The integer part, truncated toward zero, AS AN SDIDI - the §2023:15.49.4 RV1 INTEGER-PART value, whose
    /// equivalent arithmetic expression is SIGN(x) * INTEGER(ABS(x)), exact and independent of the Int128
    /// carrier: a value with a non-negative exponent is already an integer and comes back
    /// unchanged, so 10^40 is not "landed" at scale 0 (which kept only its low-order digits and answered 0); any
    /// other value drops its <c>-Exp</c> fraction digits. The result's exponent is at least zero. This is the ONE
    /// integer-part rule: INTEGER-PART, FRACTION-PART, the standard-decimal MOD/REM equivalent expressions and the
    /// compile-time §2023:7.3.6.3 GR3 truncation all read it.</summary>
    public CobolDec TruncateToInteger()
    {
        if (IsNaN) return this;
        if (Sig == 0) return new CobolDec(0, 0);
        if (Exp >= 0) return this;
        return new CobolDec(DecUnscaled.DivRemPow10(Sig, -Exp).Q, 0);
    }

    /// <summary>The greatest integer not greater than the value, AS AN SDIDI - §2023:15.44.4 RV1 INTEGER,
    /// exact and independent of the Int128 carrier: <see cref="TruncateToInteger"/> lowered by one when a negative
    /// value dropped a nonzero fraction. A value with a non-negative exponent is an integer and comes back unchanged.</summary>
    public CobolDec FloorToInteger()
    {
        if (IsNaN) return this;
        if (Sig == 0) return new CobolDec(0, 0);
        if (Exp >= 0) return this;
        var (q, rem, _) = DecUnscaled.DivRemPow10(Sig, -Exp);
        return new CobolDec(Sig < 0 && rem != 0 ? q - 1 : q, 0);
    }

    /// <summary>The exponent of the value's LEADING digit — the normalized exponent of a standard intermediate data item
    /// (§2002:8.8.1.3.1.2: "the significand shall contain exactly one non-zero digit to the left of the decimal point"):
    /// 3 for 1234.5, -1 for 0.05. Meaningless for zero, which has no leading digit (the caller tests <see cref="Sig"/>).</summary>
    public int AdjustedExponent => DecUnscaled.DigitCount(DecUnscaled.UAbs(Sig)) + Exp - 1;

    /// <summary>The value cut to at most <paramref name="digits"/> significant digits by TRUNCATION toward zero, AS AN SDIDI-shaped
    /// carrier value — the ONE spelling of "truncated to 32 significant digits" (§2002:8.8.1.3.2 addition, §2002:8.8.1.3.4
    /// multiplication, §2002:8.8.1.3.5 division). A value with that many digits or fewer comes back unchanged; zero
    /// comes back unchanged (its exponent kept).</summary>
    public CobolDec TruncateToSignificantDigits(int digits)
    {
        int drop = DecUnscaled.DigitCount(DecUnscaled.UAbs(Sig)) - digits;
        if (Sig == 0 || drop <= 0) return this;
        return new CobolDec(DecUnscaled.DivRemPow10(Sig, drop).Q, Exp + drop);
    }

    /// <summary>The precision of a STANDARD INTERMEDIATE DATA ITEM, the intermediate of ARITHMETIC IS STANDARD — "a precision
    /// of 32 decimal digits" (§2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1; the clause is not in 2023, which removed the mode).</summary>
    public const int SidiDigits = 32;

    /// <summary>The digits a standard intermediate data item is ROUNDED to where the rounding rules of standard arithmetic apply
    /// (§2002:8.8.1.3.1.3, §2014:8.8.1.3.1.3.1): "rounded to 31 digits".</summary>
    public const int SidiRoundedDigits = 31;

    /// <summary>⛔ A VALUE AS THE STANDARD INTERMEDIATE DATA ITEM HOLDS IT, the ONE run-time spelling of the standard arithmetic
    /// model of ARITHMETIC IS STANDARD (the compile-time twin is <c>CompileTimeArithmetic</c>'s 2002 mode): the
    /// exact result of an operation TRUNCATED to <see cref="SidiDigits"/> significant digits (§2002:8.8.1.3.2 addition,
    /// §2002:8.8.1.3.4 multiplication, §2002:8.8.1.3.5 division; 2014 the same), whose magnitude must lie from 10^-999 through
    /// 10^1000 - 10^968 (§2002:8.8.1.3.1.1) — "if the value is too large or too small, respectively, to be contained in a
    /// standard intermediate data item" the size error condition is raised and EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW exists
    /// (§2002:8.8.1.3.1 GR2; "Underflow is treated as a SIZE ERROR and is not rounded to zero"). The engine's own operations are
    /// asked to TRUNCATE to their 34 digits first; truncation composes, so cutting that to 32 is the exact result's 32-digit
    /// truncation. Zero is the unique in-range value of no magnitude. Under INTERMEDIATE ROUNDING IS PROHIBITED
    /// (<paramref name="intermediate"/>, §2014:8.8.1.3.1.3.3) a value that "cannot be represented exactly in a standard
    /// intermediate data item" is EC-SIZE-TRUNCATION.</summary>
    [GeneratedCodeCallable]
    public CobolDec ToSidi(CobolRounding intermediate = CobolRounding.Truncation)
    {
        var cut = TruncateToSignificantDigits(SidiDigits);
        if (intermediate == CobolRounding.Prohibited && cut.Sig != Sig && Compare(cut, this) != 0)
            throw CobolSizeError.ProhibitedIntermediate();
        if (cut.Sig == 0) return cut;
        int adjusted = cut.AdjustedExponent;
        if (adjusted > SidiMaxAdjustedExp)
            throw CobolSizeError.Overflow("standard intermediate data item exceeds its magnitude range "
                + "(ISO §2002:8.8.1.3.1.1, §2002:8.8.1.3.1 r2)");
        if (adjusted < SidiMinAdjustedExp)
            throw CobolSizeError.Underflow("standard intermediate data item is below its magnitude range "
                + "(ISO §2002:8.8.1.3.1.1, §2002:8.8.1.3.1 r2)");
        return cut;
    }

    /// <summary>A standard intermediate data item ROUNDED to <see cref="SidiRoundedDigits"/> digits under <paramref name="mode"/>
    /// — "as described for the ROUNDED phrase" (§2002:8.8.1.3.1.3; §2014:8.8.1.3.1.3.1 to .4 choose it by the
    /// INTERMEDIATE ROUNDING clause), the rule's three situations: a comparison, a function argument with no equivalent arithmetic
    /// expression, and the move to a resultant without ROUNDED. Rounding "may cause the size error condition to be raised or
    /// the EC-SIZE-OVERFLOW exception condition to exist": a 32-digit 9.99…E+999 rounds to 10^1000, outside the range.
    /// PROHIBITED rounds nothing (§2014:8.8.1.3.1.3.3): the value stays as the item holds it.</summary>
    [GeneratedCodeCallable]
    public CobolDec ToSidiRounded(CobolRounding mode)
    {
        // PROHIBITED rounds nothing: §2014:8.8.1.3.1.3.3 lists no 31-digit rounding situation, and a 32-digit value is
        // represented exactly in a standard intermediate data item.
        if (mode == CobolRounding.Prohibited) return this;
        int drop = DecUnscaled.DigitCount(DecUnscaled.UAbs(Sig)) - SidiRoundedDigits;
        if (Sig == 0 || drop <= 0) return this;
        var (q, rem, den) = DecUnscaled.DivRemPow10(Sig, drop);
        var rounded = new CobolDec(DecUnscaled.RoundFromRemainder(q, rem, den, mode), Exp + drop);
        if (rounded.AdjustedExponent > SidiMaxAdjustedExp)
            throw CobolSizeError.Overflow("standard intermediate data item exceeds its magnitude range after rounding "
                + "(ISO §2002:8.8.1.3.1.3 situation 3)");
        return rounded;
    }

    /// <summary>§2002:8.8.1.3.1.1: the leading digit's exponent runs from -999 (10^-999) through 999 (9.99…E+999).</summary>
    private const int SidiMinAdjustedExp = -999, SidiMaxAdjustedExp = 999;

    // §2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1: the magnitudes 10^-999 and 10^1000 - 10^968 (32 nines and 968 zeros).
    private static readonly CobolDec SidiMinMagnitude = new(1, SidiMinAdjustedExp);
    private static readonly CobolDec SidiMaxMagnitude = new(Pow10.AsWide(SidiDigits) - 1, SidiMaxAdjustedExp + 1 - SidiDigits);

    /// <summary>Whether the value lies in the range of a standard intermediate data item as it stands: zero, or a magnitude "10^-999
    /// through 10^1000 - 10^968, inclusive" (§2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1). <see cref="ToSidi"/> cuts a value to 32 digits
    /// first, which brings one that lies between the upper bound and 10^1000 down to the bound; this question is for a value that is
    /// not held in such an item, and answers no for it.</summary>
    public bool IsWithinSidiRange =>
        Sig == 0 || (Compare(Magnitude(this), SidiMinMagnitude) >= 0 && Compare(Magnitude(this), SidiMaxMagnitude) <= 0);

    /// <summary>⛔ THE SUBSIDIARY QUOTIENT OF DIVIDE ... GIVING ... REMAINDER ON THE SDIDI (ISO §2023:14.9.12.4 GR6c)):
    ///"a subsidiary quotient is developed that is signed and derived from the quotient by truncation of digits
    /// at the least significant end and that has the same number of digits and the same decimal point location as the
    /// data item referenced by identifier-3" — the SDIDI <paramref name="quotient"/> truncated toward zero at
    /// <paramref name="scale"/> fraction digits (the receiver's decimal point location), every integer digit kept: when no
    /// size error is raised the quotient fits identifier-3 and so has its digits already, and when one is raised with
    /// checking not enabled and the remainder is still stored, docs/CONFORMANCE.md DOC-A.1-70 follows GnuCOBOL 3.2, whose
    /// subsidiary quotient is never cut to identifier-3's digits. GR7 then forms the remainder as the SDIDI expression dividend − (subsidiary-quotient ×
    /// divisor). The result stays an SDIDI AT the quotient's own exponent (never re-expressed at <paramref name="scale"/>,
    /// which would put a 38-digit significand into a carrier whose invariant is 34): a quotient already coarser than the
    /// scale comes back with its significand untouched, so the Int128 carrier plays no part — a quotient near 4.86E+37
    /// (an unsigned 16-byte dividend, or a float past 1.7E+38) is as exact here as 7.</summary>
    [GeneratedCodeCallable]
    public static CobolDec SubsidiaryQuotient(CobolDec quotient, int scale)
    {
        if (quotient.IsNaN) return quotient;
        Int128 sig = quotient.Sig;
        int exp = quotient.Exp;
        int e = exp + scale;                                    // the decimal places between the quotient's last digit and the scale
        if (e < 0)
        {
            sig = -e > 38 ? 0 : DecUnscaled.DivRemPow10(sig, -e).Q;         // truncation toward zero at the receiver's scale
            exp = -scale;
        }
        // A ZERO subsidiary quotient has "the same decimal point location as the data item referenced by identifier-3":
        // it is held at the receiver's scale, never at exponent 0.
        return sig == 0 ? Zero(-(long)scale) : new CobolDec(sig, exp);
    }

    /// <summary>Exponentiation in standard-decimal arithmetic (ISO §2023:8.8.1.5.4). An INTEGER exponent evaluates by
    /// binary square-and-multiply over <see cref="Mul"/> — for exponents 1–4 this performs exactly the r2a–r2d
    /// equivalent expressions (SDIDI multiplication is commutative with a single per-operation rounding, so
    /// b×(b×b) ≡ (b×b)×b digit-for-digit), and for larger integers it is the r2e implementor-defined equivalent
    /// expression whose every multiplication/division follows the §2023:8.8.1.5.3 IEC 60559 rules; EVERY negative
    /// exponent is r3's 1/(b ** |e|) via <see cref="Div"/>, written once here over
    /// <see cref="DecPower.PowMagnitude"/>. A NON-integer exponent (positive base only —
    /// §2023:8.8.1.2 GR6c) is the r2e implementor-defined equivalent expression, and THIS implementation's choice is
    /// stated in <see cref="DecPower.PowCore"/> / <see cref="DecPower.Half"/>: <c>FUNCTION SQRT(operand-1)</c> at |operand-2| = ½,
    /// and <c>exp(operand-2 × ln operand-1)</c> developed entirely on SDIDI operands everywhere else.
    /// EC-SIZE-EXPONENTIATION legs: 0 ** 0 (GR4),
    /// zero base with a non-positive exponent (§2023:8.8.1.2 GR6a), and a negative base with a non-integer exponent
    /// (§2023:8.8.1.2 GR6c), screened by the one <see cref="CobolPower.ScreenRule6(CobolDec, CobolDec, bool)"/>. Every step is range-checked at the decimal128 bounds (§2023:8.8.1.5.2 GR2, via the ONE
    /// <see cref="Round34Wide"/> clamp).</summary>
    [GeneratedCodeCallable]
    public static CobolDec Pow(CobolDec b, CobolDec e, CobolRounding mode) => DecPower.PowDeveloped(b, e, mode, standardIntermediate: false);

    /// <summary><see cref="Pow"/> under ARITHMETIC IS STANDARD: every multiplication of an integer power's development is a
    /// standard intermediate data item, truncated to 32 digits (§2002:8.8.1.3.6 rules 2c and 2d, each multiplication per
    /// §2002:8.8.1.3.4; <see cref="DecPower.MulStep"/>), so <c>B ** 3</c> is <c>(B * B) * B</c>.</summary>
    [GeneratedCodeCallable]
    public static CobolDec PowStandard(CobolDec b, CobolDec e, CobolRounding mode) => DecPower.PowDeveloped(b, e, mode, standardIntermediate: true);

    /// <summary>|v| — exact: the magnitude of a sign-magnitude carrier is a sign flip, never an operation.</summary>
    internal static CobolDec Magnitude(CobolDec v) => v.Sig < 0 ? new CobolDec(-v.Sig, v.Exp) : v;

    /// <summary>The magnitude of <paramref name="v"/> with the sign <paramref name="negative"/> states.</summary>
    internal static CobolDec Signed(CobolDec v, bool negative) => v.Sig < 0 == negative ? v : Negate(v);

    /// <summary>The value's FRACTION DIGITS: the decimal places <paramref name="value"/> is HELD at, <c>-Exp</c> (0 for an
    /// exponent of 0 or more). ⛔ THE WRITTEN OR DECLARED SCALE, NEVER A COUNT THAT DEPENDS ON THE VALUE (numeric design D2;
    /// CONFORMANCE.md DOC-A.1-123). An operand lifted EXACTLY keeps the scale it
    /// was written or declared at: a floating-point literal its significand's places less its exponent (`2.50E0` is
    /// 250 × 10^-2, so 2, the 2 of `2.50` and of a <c>PIC 9V99</c> item; `1.0E-15` has the 16 of `0.0000000000000010`), a
    /// NUMVAL-family value its argument's written places (`NUMVAL ("2.50")` has 2), an item lifted to the SDIDI its
    /// declared scale. A value an operation formed (a function's returned value, a power formed on the SDIDI) has the places
    /// its result is held at: an exact sum or product keeps its operands' (the larger, the sum), a ZERO operand's places
    /// included and a zero result's too (<see cref="Zero"/>: `0.000 + 2.5` has 3, as `0.001 + 2.5` has), and a
    /// result the SDIDI rounded holds its 34 significant digits. It is the precision a NESTED native quotient gives an SDIDI operand whose
    /// precision the compiler cannot know (<see cref="CobolDecWithPrecision.Own"/>), and the compiler computes the same for
    /// a floating-point literal. Counting the value's SIGNIFICANT fraction digits instead would drop a trailing zero, so
    /// `2.50E0` and `NUMVAL ("2.50")` would have 1 where `2.50` has 2, and a quotient over them would be truncated one place sooner.
    /// A significand the SDIDI has rounded has at most 34 digits, so the precision ends at most 33 places past the
    /// leading digit: it is bounded by the significand, never by the expression's depth.</summary>
    public static int FractionDigits(CobolDec value) => value.Exp < 0 && !value.IsNaN ? -value.Exp : 0;

    /// <summary>The negation of <paramref name="value"/>, its operand evaluated once (the renderer spelled it
    /// <c>new CobolDec(-(x).Sig, (x).Exp)</c>, which evaluated the operand expression twice).</summary>
    [GeneratedCodeCallable]
    public static CobolDec Negate(CobolDec value) => new(-value.Sig, value.Exp);

    [GeneratedCodeCallable]
    public static CobolDec Add(CobolDec a, CobolDec b, CobolRounding mode) => AddSigned(a, b, negateB: false, mode);

    [GeneratedCodeCallable]
    public static CobolDec Sub(CobolDec a, CobolDec b, CobolRounding mode) => AddSigned(a, b, negateB: true, mode);

    private static CobolDec AddSigned(CobolDec a, CobolDec b, bool negateB, CobolRounding mode)
    {
        if (a.IsNaN || b.IsNaN) return NaN;
        if (a.IsInfinite && b.IsInfinite && (a.Sig < 0) != (b.Sig < 0 ^ negateB)) return InvalidOperation(a, b);
        if (a.IsInfinite) return a;                                 // an infinity and any other addend: that infinity
        if (b.IsInfinite) return negateB ? Negate(b) : b;
        Int128 bSig = negateB ? -b.Sig : b.Sig;
        if (a.Sig == 0 || bSig == 0)
        {
            // ⛔ A ZERO OPERAND CARRIES ITS PLACES LIKE ANY OTHER VALUE. The exact sum
            // is the other operand, and ISO/IEC 60559 5.4.1 (ISO §2023:8.8.1.5.3) holds an exact sum at the PREFERRED EXPONENT,
            // the smaller of the two: `0.000 + 2.5` is 2.500, as `0.001 + 2.5` is 2.501. Returning the other operand at its
            // own exponent made the places a sum is held at depend on whether an operand's VALUE was zero.
            (Int128 sig, int exp) = a.Sig == 0 ? (bSig, b.Exp) : (a.Sig, a.Exp);
            int preferred = Math.Min(a.Exp, b.Exp);
            if (sig == 0) return Zero(preferred);
            // The exponent moves toward the preferred one as far as the 34-digit significand holds — exact, since only
            // zeros are appended: the representation of the exact sum nearest the preferred exponent.
            int down = Math.Min(exp - preferred, 34 - DecUnscaled.DigitCount(DecUnscaled.UAbs(sig)));
            if (down > 0) { sig *= Pow10.AsWide(down); exp -= down; }
            return Round34(sig, exp, sticky: false, mode);
        }

        // Align to the smaller exponent. Shift the higher-exponent significand UP while it fits the wide scratch
        // (38 digits); if the gap is larger, shift the LOWER one DOWN and account for its dropped tail — which has
        // the low operand's SIGN and so can pull the exact magnitude below the shifted sum as well as above it
        // (see the residual arm below). The tail lies below the result's 34-digit precision.
        (Int128 hiSig, int hiExp, Int128 loSig, int loExp) =
            a.Exp >= b.Exp ? (a.Sig, a.Exp, bSig, b.Exp) : (bSig, b.Exp, a.Sig, a.Exp);
        int gap = hiExp - loExp;
        int upRoom = 38 - DecUnscaled.DigitCount(DecUnscaled.UAbs(hiSig));
        int up = Math.Min(gap, upRoom);
        hiSig *= Pow10.AsWide(up);
        int residual = gap - up;
        if (residual > 0)
        {
            // Down-shift the low operand by the residual; the dropped tail is nonzero exactly when `dropped`, and it
            // has the SIGN OF THE LOW OPERAND.
            Int128 loOriginal = loSig;
            (loSig, bool dropped) = DecUnscaled.ShiftDownSticky(loSig, residual);
            loExp += residual;
            Int128 near = hiSig + loSig;
            if (!dropped) return Round34(near, loExp, sticky: false, mode);
            // ⛔ THE DROPPED TAIL IS A SIGNED QUANTITY, AND THE STICKY BIT IS NOT. C# division
            // truncates toward zero, so the down-shifted low operand is always a little CLOSER TO ZERO than the
            // exact one: the exact sum is `near + tail` with |tail| < 1 unit and sign(tail) = sign(loOriginal).
            //   · tail and `near` of one sign — the exact magnitude is |near| + |tail|: `near` with sticky is the
            //     exact "truncated result plus a positive remainder" Round34Wide rounds.
            //   · tail and `near` of opposite signs (a SUBTRACTION, or an addition of opposite-signed operands) —
            //     the exact magnitude is |near| − |tail|, i.e. one unit below |near| plus a positive remainder, so
            //     the truncated magnitude is |near| − 1 and the remainder is (1 − |tail|) > 0. Folding the tail in as
            //     a bare sticky bit read it as EXCESS in the result's direction, which over-stated the magnitude:
            //     `1 − 1.0E−50` held 1.000…0 (and TRUNCATION kept it) where §2023:11.9.11.2 GR3e owes the nearest SDIDI
            //     value NEARER ZERO, 0.999…9 (34 nines).
            // The jam is exact only while the digits that decide the rounding all come from `near`, i.e. while
            // |near| − 1 still has ≥ 35 digits. That holds whenever the operands are the ≤ 34-digit results every
            // operation returns (the shifted high operand alone is ≥ 10^37 and the shifted low one < 10^33); a
            // 38-digit operand built by CobolDec.From can cancel `near` down to a few digits, where the tail's OWN
            // digits are significant — that case is computed exactly instead: near·10^residual + (loOriginal mod
            // 10^residual) is an Int128 whenever |near| < 10^35 (residual is 1 there: the shifted high operand alone is ≥ 10^37).
            int tailSign = loOriginal < 0 ? -1 : 1;
            if (near == 0 || Int128.Abs(near) < Pow10.AsWide(35))
            {
                Int128 scale = Pow10.AsWide(residual);
                Int128 exact = near * scale + loOriginal % scale;
                return Round34(exact, loExp - residual, sticky: false, mode);
            }
            if (Int128.Sign(near) != tailSign) near -= Int128.Sign(near);   // one unit toward zero; the remainder is positive
            return Round34(near, loExp, sticky: true, mode);
        }
        return Round34(hiSig + loSig, loExp, sticky: false, mode);
    }

    /// <summary>Multiply: the exact 256-bit product reduces to 34 significant digits (§2023:8.8.1.5).</summary>
    [GeneratedCodeCallable]
    public static CobolDec Mul(CobolDec a, CobolDec b, CobolRounding mode)
    {
        if (a.IsNaN || b.IsNaN) return NaN;
        bool negative = (a.Sig < 0) ^ (b.Sig < 0);
        if (a.IsInfinite || b.IsInfinite)
            return a.Sig == 0 || b.Sig == 0 ? InvalidOperation(a, b) : Signed(a.IsInfinite ? a : b, negative);
        var (hi, lo) = CobolWide.Mul128(DecUnscaled.UAbs(a.Sig), DecUnscaled.UAbs(b.Sig));
        return Round34Wide(hi, lo, negative, a.Exp + b.Exp, mode);
    }

    /// <summary>⛔ THE EXACT 256-BIT MAGNITUDE <paramref name="hi"/>:<paramref name="lo"/> × 10^<paramref name="exp"/>
    /// (sign <paramref name="negative"/>) reduced to 34 significant digits by ROUND-TO-ODD — the one reduction
    /// <see cref="CobolWide.ToDec"/> makes of an exact product, sum or power. Native arithmetic rounds ONCE, at the final transfer
    /// (§2023:14.7 NOTE 1), and that transfer's mode has to see whether anything lay beyond the 34th digit — a bare truncation hid it (a
    /// product 1 + 2e-30 + 1e-60 under ROUNDED AWAY-FROM-ZERO stored …002 where …003 is owed; a product above a NEAREST-EVEN tie became
    /// the tie; PROHIBITED stored an inexact product silently). Round-to-odd keeps the truncated magnitude when its last digit is odd
    /// and the next one up when it is even, whenever digits were dropped: the stored neighbour is never on a rounding boundary of a
    /// coarser precision, so rounding THIS value to the receiver's ≤ 31 digit positions (a margin of at least 3 digits, only 2 are
    /// needed) in ANY mode equals rounding the exact value once. A value of ≤ 34 digits is exact and unchanged.</summary>
    internal static CobolDec FromWideToOdd(bool negative, UInt128 hi, UInt128 lo, int exp) =>
        Round34Wide(hi, lo, negative, exp, CobolRounding.Truncation, jam: true);

    /// <summary>⛔ THE EXACT PRODUCT OF TWO SCALED OPERANDS, TRANSFERRED ONCE TO <paramref name="resultScale"/> — the
    /// FINAL TRANSFER of a native multiplication whose scaled operands could leave <c>Int128</c>
    /// (<c>NumericRenderer.Multiply</c>). The exact 256-bit product is
    /// rounded ONCE to the result scale with the RECEIVER's mode and lands as an unscaled <see cref="Int128"/> —
    /// the multiplicative twin of <see cref="CobolNum.Divide"/>'s outermost division, so the receiver's ROUNDED phrase
    /// sees every digit of the product whatever width the receiver is. <see cref="FromWideToOdd"/> cannot do this job for a
    /// receiver that holds more than 32 digits: a 16-byte COMP-5 item owns a 38-digit container
    /// (DOC-A.1-208), and an SDIDI product keeps 34.
    /// <para>The two statement dispositions are <see cref="ToUnscaled"/>'s and <see cref="ToUnscaledChecked"/>'s, the final
    /// transfer's pair. <paramref name="checkedTransfer"/> — the statement is under ON SIZE ERROR / EC-SIZE checking —
    /// raises on a product the Int128 carrier cannot hold, which no fixed-point receiver can hold either (§2023:14.7.5 case 3,
    /// EC-SIZE-TRUNCATION); unchecked, such a product keeps the low-order digits a ≤38-digit store can use, which the
    /// store's own capacity rules then apply to. ROUNDED MODE IS PROHIBITED on an inexact product, or on one the carrier cannot hold, raises
    /// <see cref="CobolSizeError.ProhibitedInexact"/> in BOTH forms (§2023:14.7.4.3 GR7), as
    /// <see cref="CobolNum.Divide"/> does for a quotient.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 MulAtScale(Int128 a, int aScale, Int128 b, int bScale, int resultScale, CobolRounding mode,
                                    bool checkedTransfer)
    {
        if (a == 0 || b == 0) return 0;
        var (hi, lo) = CobolWide.Mul128(DecUnscaled.UAbs(a), DecUnscaled.UAbs(b));
        return DecUnscaled.TransferWide((a < 0) ^ (b < 0), hi, lo, aScale + bScale - resultScale, mode, checkedTransfer);
    }

    /// <summary>Divide: the dividend pre-scales so the exact quotient carries ≥34 significant digits, the
    /// shift-subtract 256÷128 division yields quotient+remainder, and one rounding lands the SDIDI result.
    /// A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (§2023:14.7.5 case 2), checked or not — the SDIDI
    /// arm of the three value lanes' one zero-divisor rule.</summary>
    [GeneratedCodeCallable]
    public static CobolDec Div(CobolDec a, CobolDec b, CobolRounding mode) => Div(a, b, mode, jam: false);

    /// <summary>The quotient, reduced to 34 significant digits by ROUND-TO-ODD — <see cref="FromWideToOdd"/>'s sibling for
    /// <c>CobolNum.Divide</c>'s alignment-past-the-carrier path: the remainder of the division and any
    /// digit dropped by the reduction make the result inexact, and an inexact result keeps an ODD last digit, so the
    /// caller's single rounding to the result scale (any mode, ≥ 2 digits coarser) equals rounding the exact quotient.</summary>
    public static CobolDec DivToOdd(CobolDec a, CobolDec b) => Div(a, b, CobolRounding.Truncation, jam: true);

    /// <summary>⛔ THE FINAL-TRANSFER NATIVE QUOTIENT OF SDIDI OPERANDS (DOC-A.1-123): the quotient reduced to 34 digits
    /// by ROUND-TO-ODD, so the receiver's ONE rounding equals rounding the exact quotient. <see cref="Div(CobolDec, CobolDec, CobolRounding)"/>
    /// rounded at the program's mode here and the receiver rounded again: `9.99…9E-1 / 2.0E0`, an exact 35th-digit tie, stored 1 under
    /// ROUNDED and .5000… in a truncating receiver, where the value is below .5. PROHIBITED keeps its screening (§2023:11.9.11.2 GR3d:
    /// an inexact quotient raises EC-SIZE-TRUNCATION), the one mode the jam would hide. The STANDARD-DECIMAL lane does not come here:
    /// its quotient IS an SDIDI value (§2023:8.8.1.5) and rounds at the program's mode.
    /// <para>⛔ <paramref name="floatSignificandDigits"/> is the significand of a FLOATING-POINT EDITED receiver (§2023:13.18.40.3 SR15; 0 for
    /// any other), and the reduction then keeps that many digits plus two: round-to-odd at 34 digits serves the
    /// receiver's one rounding only while the receiver is at least two digits coarser, so a significand of 33 to 36 digits took
    /// <c>Div</c> at the program's mode, a 34-digit rounding the receiver rounded again. The wider quotient is a <see cref="CobolDec"/>
    /// of up to 38 digits that only the receiver's store reads (<c>FloatEdit.FormatFloatStore</c>), never another SDIDI operation.</para></summary>
    [GeneratedCodeCallable]
    public static CobolDec DivFinal(CobolDec a, CobolDec b, CobolRounding mode, int floatSignificandDigits = 0) =>
        mode == CobolRounding.Prohibited || floatSignificandDigits <= 32 || a.IsNonFinite || b.IsNonFinite
            ? Div(a, b, mode, jam: mode != CobolRounding.Prohibited)
            : CobolBig.QuotientToOdd(a.Sig, a.Exp, b.Sig, b.Exp, floatSignificandDigits + 2);

    private static CobolDec Div(CobolDec a, CobolDec b, CobolRounding mode, bool jam)
    {
        if (a.IsNaN || b.IsNaN) return NaN;
        if (b.Sig == 0) throw CobolSizeError.ZeroDivide();
        if (a.IsInfinite || b.IsInfinite) return QuotientOfInfinity(a, b);
        // A zero dividend's exact quotient is zero at ISO/IEC 60559 5.4.1's preferred exponent for a division, the
        // dividend's less the divisor's (ISO §2023:8.8.1.5.3), never at exponent 0.
        if (a.Sig == 0) return Zero((long)a.Exp - b.Exp);
        bool negative = (a.Sig < 0) ^ (b.Sig < 0);
        UInt128 den = DecUnscaled.UAbs(b.Sig);

        // Pre-scale the numerator so the integer quotient has 34–36 significant digits.
        // ⛔ THE PRE-SCALE MAY EXCEED 10^38 AND MUST STILL BE APPLIED IN FULL (a quotient that is too small otherwise):
        // a short numerator over a long denominator wants scaleUp = 34 + digits(den) − digits(num) + 1, up to 73
        // for a 1-digit numerator and a 38-digit denominator. A multiplier CAPPED at 10^38 while the
        // result exponent still subtracted the UNCAPPED scaleUp would be wrong: `100000 / 123456789012345678901234567890`
        // (scaleUp 59) would answer 0 under STANDARD-DECIMAL where 8.1E-25 is owed — wrong by 10^(scaleUp − 38).
        // ScaledQuotient applies it in full, in two exact steps.
        UInt128 num = DecUnscaled.UAbs(a.Sig);
        var (scaleUp, exp) = QuotientPlan(a, b, num, den);
        var (q, rem) = DecUnscaled.ScaledQuotient(num, scaleUp, den);

        // ⛔ AN EXACT QUOTIENT IS HELD AT THE PREFERRED EXPONENT, NOT PADDED TO 34 DIGITS. ISO §2023:8.8.1.5.3
        // performs division as ISO/IEC 60559:2020 5.4.1 does, whose exact result takes the exponent nearest the preferred
        // one that the format holds — the dividend's less the divisor's (the zero dividend above) — and only an INEXACT
        // quotient fills the 34 digits. The pre-scale gives q 34–36 digits whatever the value, so without this `6 / 3` is
        // 2000…0E-33 and DISPLAY, a function's places (CobolDecWithPrecision.Own) and the working scale of a quotient nested
        // over it all read 33 places the value does not have. A zero remainder makes the quotient exact; a nonzero one, or
        // a nonzero digit Round34Wide drops, keeps all 34 digits.
        if (rem == 0) q = DecUnscaled.ToPreferredExponent(q, ref exp, a.Exp - b.Exp);

        // q < 10^37 by construction → fits Int128. Round to 34 digits, folding the division remainder into sticky.
        return Round34Wide(0, q, negative, exp, mode, extraSticky: rem != 0, jam: jam);
    }

    /// <summary>The quotient where either operand is infinite and the divisor is not zero: an infinity over a finite value is infinite, a
    /// finite value over an infinity is zero, each exact.</summary>
    private static CobolDec QuotientOfInfinity(CobolDec a, CobolDec b) =>
        !b.IsInfinite ? Signed(a, (a.Sig < 0) ^ (b.Sig < 0)) : a.IsInfinite ? InvalidOperation(a, b) : Zero(0);

    /// <summary>The pre-scale <see cref="Div"/> gives the numerator so the integer quotient has 34–36 significant
    /// digits, and that quotient's exponent — the one plan <see cref="Div"/> and <see cref="DivTruncatedToOdd"/> share,
    /// so neither derives them twice.</summary>
    private static (int ScaleUp, int Exp) QuotientPlan(CobolDec a, CobolDec b, UInt128 num, UInt128 den)
    {
        int scaleUp = Math.Max(0, 34 + DecUnscaled.DigitCount(den) - DecUnscaled.DigitCount(num) + 1);
        return (scaleUp, a.Exp - scaleUp - b.Exp);
    }

    /// <summary>⛔ A NESTED NATIVE QUOTIENT ON THE SDIDI (CONFORMANCE.md DOC-A.1-123):
    /// the quotient TRUNCATED at <paramref name="scale"/> fraction digits — the one rule a nested native quotient has on
    /// every lane (the scaled <c>CobolNum.Divide</c> at that scale, <see cref="CobolWide.DivTruncated"/>) — then held to
    /// the SDIDI's 34 significant digits by ROUND-TO-ODD (<see cref="FromWideToOdd"/>'s reduction). A truncated quotient of at
    /// most 34 digits is therefore EXACT, and the lane never changes the value: `2 / 7 * 7` at a working scale of 20 is
    /// 1.99999999999999999996 whether the 2 is an item, an intrinsic's value or a product the compiler could not bound.
    /// <see cref="DivToOdd"/> rounds the EXACT quotient to 34 digits instead, and the product above it rounded back up to
    /// 2. Only the digits of the truncated quotient count: a remainder below 10^-<paramref name="scale"/> is not part of
    /// the value and never makes it inexact. A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5
    /// case 2), checked or not.</summary>
    [GeneratedCodeCallable]
    public static CobolDec DivTruncatedToOdd(CobolDec a, CobolDec b, int scale)
    {
        if (a.IsNaN || b.IsNaN) return NaN;
        if (b.Sig == 0) throw CobolSizeError.ZeroDivide();
        if (a.IsInfinite || b.IsInfinite) return QuotientOfInfinity(a, b);
        // A zero quotient is the truncated quotient at 10^-scale, where the arm below holds every quotient it truncates
        // to fewer digits than Div's, never at exponent 0.
        if (a.Sig == 0) return Zero(-(long)scale);
        bool negative = (a.Sig < 0) ^ (b.Sig < 0);
        UInt128 num = DecUnscaled.UAbs(a.Sig), den = DecUnscaled.UAbs(b.Sig);
        var (scaleUp, exp) = QuotientPlan(a, b, num, den);  // Div's 34–36-digit quotient: its pre-scale and its exponent
        if (exp >= -scale)
        {
            // The truncated quotient has at least as many digits as Div's: its 34-digit truncation is Div's, and it is
            // inexact when a dropped digit of Div's quotient, or a digit of the remainder ABOVE 10^-scale, is nonzero.
            var (q, rem) = DecUnscaled.ScaledQuotient(num, scaleUp, den);
            return Round34Wide(0, q, negative, exp, CobolRounding.Truncation,
                extraSticky: DecUnscaled.RemainderReaches(rem, den, exp + scale), jam: true);
        }
        // The truncated quotient has fewer digits than Div's: form it exactly at 10^-scale.
        int up = a.Exp - b.Exp + scale;                     // below scaleUp, so ScaledQuotient's bounds hold
        UInt128 truncated;
        if (up >= 0) truncated = DecUnscaled.ScaledQuotient(num, up, den).Quotient;
        else if (-up > 38) truncated = 0;                   // the divisor × 10^-up is at least 10^39, past any significand
        else
        {
            var (hi, lo) = CobolWide.Mul128(den, (UInt128)Pow10.AsWide(-up));
            truncated = hi != 0 ? 0 : num / lo;
        }
        return Round34Wide(0, truncated, negative, -scale, CobolRounding.Truncation, jam: true);
    }

    /// <summary>Algebraic comparison (−1/0/+1) — exact: equal orders of magnitude align within the wide range;
    /// different orders decide by magnitude. ⛔ A RELATION CONDITION ASKS <see cref="CompareEquality"/> OR
    /// <see cref="CompareOrder"/>, whose answer is a relation's when an operand is a NaN. This one is the total order a body selects or
    /// screens by, and places a NaN below every value and equal to itself. An infinity is past every finite value and equal to an infinity of
    /// its sign.</summary>
    public static int Compare(CobolDec a, CobolDec b)
    {
        if (a.IsNaN || b.IsNaN) return a.IsNaN ? b.IsNaN ? 0 : -1 : 1;
        int sa = a.Sig == 0 ? 0 : a.Sig < 0 ? -1 : 1;
        int sb = b.Sig == 0 ? 0 : b.Sig < 0 ? -1 : 1;
        if (sa != sb) return sa.CompareTo(sb);
        if (sa == 0 || (a.IsInfinite && b.IsInfinite)) return 0;
        int oa = DecUnscaled.DigitCount(DecUnscaled.UAbs(a.Sig)) + a.Exp;   // order of magnitude (digits left of 10^0)
        int ob = DecUnscaled.DigitCount(DecUnscaled.UAbs(b.Sig)) + b.Exp;
        if (oa != ob) return sa > 0 ? oa.CompareTo(ob) : ob.CompareTo(oa);
        // Same order ⇒ aligning to the smaller exponent lands both within 34+|order-gap=0| ≤ 38 digits.
        int e = Math.Min(a.Exp, b.Exp);
        Int128 av = a.Sig * Pow10.AsWide(a.Exp - e), bv = b.Sig * Pow10.AsWide(b.Exp - e);
        return av.CompareTo(bv);
    }

    /// <summary>The comparison an equality relation (= or &lt;&gt;) tests against zero: a NaN is equal to no value, itself included, and
    /// the comparison signals nothing.</summary>
    [GeneratedCodeCallable]
    public static int CompareEquality(CobolDec a, CobolDec b) => a.IsNaN || b.IsNaN ? 1 : Compare(a, b);

    /// <summary>The comparison an ordering relation (&lt;, &lt;=, &gt;, &gt;=) tests against zero. With a NaN operand the operands are
    /// unordered, "a combination of operands" that "results in the signaling of an 'invalid operation' state" (§2014:8.8.1.5,
    /// §2023:8.8.1.5.1), so EC-DATA-INCOMPATIBLE exists; with checking for it off the relation is false:
    /// <paramref name="unordered"/> is the three-way result that makes the relation written false.</summary>
    [GeneratedCodeCallable]
    public static int CompareOrder(CobolDec a, CobolDec b, int unordered)
    {
        if (!a.IsNaN && !b.IsNaN) return Compare(a, b);
        ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible, "a NaN operand of an ordering relation in standard-decimal arithmetic (ISO §2023:8.8.1.5.1)");
        return unordered;
    }

    /// <summary>The value as an unscaled integer at <paramref name="scale"/> fraction digits, rounded with the
    /// RECEIVER's mode — the UNCHECKED §2023:14.7 final transfer (a MOVE, or an arithmetic statement with no SIZE
    /// ERROR phrase and no EC-SIZE checking): a magnitude past the Int128 carrier keeps only the low-order digits
    /// a ≤38-digit store could use, which is the same high-order truncation the store then applies to a value
    /// that overflows its picture (§2023:14.9.25.4 GR6 for MOVE; the documented no-phrase disposition for arithmetic).
    /// The CHECKED transfer is <see cref="ToUnscaledChecked"/>.</summary>
    [GeneratedCodeCallable]
    public Int128 ToUnscaled(int scale, CobolRounding mode) => ToUnscaledCore(scale, mode, checkedTransfer: false);

    /// <summary><see cref="ToUnscaled"/> into a native binary container of <paramref name="bits"/> bits (<see cref="CobolExact.ToUnscaledBits"/>): the same value while
    /// the <see cref="Int128"/> carrier provably holds it, else its low-order bits.</summary>
    internal Int128 ToUnscaledBits(int scale, CobolRounding mode, int bits) =>
        IsNaN || (long)DecUnscaled.DigitCount(DecUnscaled.UAbs(Sig)) + Exp + scale <= 38 ? ToUnscaled(scale, mode) : CobolExact.FromDec(this).ToUnscaledBits(scale, mode, bits);

    /// <summary>The SIZE-ERROR-CHECKED §2023:14.7 final transfer: identical to <see cref="ToUnscaled"/>
    /// except that a magnitude the Int128 carrier cannot hold — which no fixed-point receiver can hold either —
    /// raises <see cref="CobolSizeError"/> EC-SIZE-TRUNCATION (§2023:14.7.5 case 3: "the result of an arithmetic
    /// statement is further from zero than permitted for the associated resultant data item"; no-phrase rule 4
    /// names the condition) instead of returning the low-order digits. ⛔ The unchecked arm's "keep only the
    /// digits a store could use" returned 0 for 10¹⁰⁰, and <c>FixedPointStore.TryStore(CobolDec, …)</c> then
    /// capacity-checked THAT 0 and stored it — under STANDARD-DECIMAL <c>COMPUTE X5 = 10 ** 100 ON SIZE ERROR</c>
    /// ran NOT ON SIZE ERROR and overwrote the receiver, where storing rule 1 requires it unchanged.
    /// <c>TryStore(CobolDec)</c> and the emitter's checked numeric-edited transfer ride this one.</summary>
    [GeneratedCodeCallable]
    public Int128 ToUnscaledChecked(int scale, CobolRounding mode) => ToUnscaledCore(scale, mode, checkedTransfer: true);

    /// <summary>The INTERMEDIATE landing: an SDIDI value entering the native Int128 carrier as an
    /// argument, an arithmetic operand or a subscript — never a store. A magnitude the carrier cannot hold at
    /// <paramref name="scale"/> is the §2023:14.7.5 case-5 size error condition (the intermediate range is checked,
    /// A.1 item 179): EC-SIZE-OVERFLOW, never the low-order digits — a value-semantics consumer has no capacity
    /// check downstream to catch a truncated value (a native integer power past the window must not reach
    /// FUNCTION MOD as such digits or as a saturated sentinel).</summary>
    [GeneratedCodeCallable]
    public Int128 ToUnscaledIntermediate(int scale, CobolRounding mode) => ToUnscaledCore(scale, mode, checkedTransfer: true, intermediate: true);

    /// <summary>⛔ THE UNSIGNED 16-BYTE LANDING: the value's MAGNITUDE as an unscaled integer at
    /// <paramref name="scale"/> in <c>[0, 2^128)</c>, rounded with the receiver's <paramref name="mode"/> — the §2023:14.7 final
    /// transfer into an UNSIGNED 16-byte binary container, whose range (DOC-A.1-208, kb/Work R10: the item owns
    /// its full container) reaches past <see cref="Int128.MaxValue"/>, the ceiling of <see cref="ToUnscaled"/> and
    /// <see cref="ToUnscaledChecked"/>. Before this twin a standard-decimal result in <c>[2^127, 2^128)</c> that the receiver
    /// holds was §2023:14.7.5 case 3's size error, and a no-phrase store kept the low-order DIGITS of it (§2023:14.7.5 applies to "a
    /// value further from zero than permitted for the associated resultant data item", which this is not). The
    /// magnitude is the unsigned receiver's stored value (§2023:14.9.25.4 GR6 d 2 b); a negative result is rounded as signed,
    /// first, like every other landing. A magnitude past 2^128 is the signed twin's disposition (checked: EC-SIZE-TRUNCATION;
    /// unchecked: the low-order digits a ≤38-digit store can use), because it is the same value past every container.</summary>
    internal UInt128 ToUnscaledMagnitude(int scale, CobolRounding mode, bool checkedTransfer)
    {
        int shift = Exp + scale;
        if (Sig != 0 && shift >= 0 && shift <= 38)
        {
            var (hi, lo) = CobolWide.Mul128(DecUnscaled.UAbs(Sig), (UInt128)Pow10.AsWide(shift));
            if (hi == 0) return lo;
        }
        return DecUnscaled.UAbs(ToUnscaledCore(scale, mode, checkedTransfer));
    }

    private Int128 ToUnscaledCore(int scale, CobolRounding mode, bool checkedTransfer, bool intermediate = false)
    {
        int shift = Exp + scale;
        if (Sig == 0) return 0;
        if (shift >= 0)
        {
            Int128 sig = Sig;
            // ⛔ THE CARRIER'S OWN FIT TEST, NOT A DIGIT COUNT: "at most 38 digits" refused every
            // 39-digit value although Int128 holds up to 1.7 × 10^38 — a standard-decimal result of about
            // -1.7014E+38 (inside the container of a 16-byte COMP-5 receiver) was a size error — and
            // Int128.Abs(MinValue) threw. CobolNum.WideningFits is the one predicate every widening shares.
            if (!CobolNum.WideningFits(sig, shift))
            {
                if (intermediate)
                    throw CobolSizeError.IntermediateOverflow("an intermediate value exceeds the native Int128 carrier at this scale");
                // Past the carrier: the one landing (checked: EC-SIZE-TRUNCATION; unchecked: the low-order digits a
                // ≤38-digit store could ever use, to which the store's own capacity rules apply).
                return Int128Landing.LandAppended(sig < 0, 0, DecUnscaled.UAbs(sig), shift, mode, checkedTransfer, "standard-decimal result");
            }
            return sig * Pow10.AsWide(shift);
        }
        var (q, rem, den) = DecUnscaled.DivRemPow10(Sig, -shift);
        return DecUnscaled.RoundFromRemainder(q, rem, den, mode);
    }

    /// <summary>The SDIDI square root (ISO §2023:15.84.4 RV1/r2) — the ONE §15 function whose
    /// standard-mode returned value the standard fixes EXACTLY: "computed to 34 digits, and the result rounded
    /// to 34 digits according to the rules for standard-decimal arithmetic" (r2), with "argument-1 is not
    /// rounded" (r1 — the EXACT operand enters: a fixed-point operand converts exactly, §2023:8.8.1.5.2). Computed
    /// as an EXACT integer floor square root over the significand scaled to ≥ 71 digits at an even power — the
    /// 36–37-digit integer root carries 2–3 guard digits below the 34-digit rounding position, and the floor
    /// remainder becomes the sticky bit, so <see cref="Round34(Int128, int, bool, CobolRounding)"/>'s landing is
    /// CORRECTLY rounded in every mode (a tie exists only when the root is exact, and then sticky is false).
    /// Negative arguments are the caller's §2023:15.84.3 AR2 screen; a defensive zero comes back for them.</summary>
    public static CobolDec Sqrt(CobolDec v, CobolRounding mode)
    {
        if (v.IsNaN || (v.IsInfinite && v.Sig > 0)) return v;
        // The root of a zero is zero at ISO/IEC 60559's preferred exponent for a square root, half the operand's rounded
        // down (`SQRT (0.0000)` is 0.00), never exponent 0.
        if (v.Sig == 0) return Zero((long)Math.Floor(v.Exp / 2.0));
        if (v.Sig < 0) return new CobolDec(0, 0);
        var sig = (System.Numerics.BigInteger)v.Sig;
        int digits = DecUnscaled.DigitCount((UInt128)v.Sig);
        int k = 72 - digits;
        if (((v.Exp - k) & 1) != 0) k++;
        var n = sig * System.Numerics.BigInteger.Pow(10, k);
        var q = DecUnscaled.ISqrt(n);
        bool exact = q * q == n;
        // An EXACT root is held at the preferred exponent, half the operand's rounded down (ISO §2023:15.84.4 RV2: "rounded to 34
        // digits according to the rules for standard-decimal arithmetic", which Annex D.18.2.1 says take SQRT's definition from
        // ISO/IEC 60559; the zero above is held there too), not padded to the 36 digits the scaling gives: `SQRT (4)` is 2,
        // not 2000…0E-35 (ToPreferredExponent).
        int exp = (v.Exp - k) / 2;
        UInt128 root = (UInt128)q;
        if (exact) root = DecUnscaled.ToPreferredExponent(root, ref exp, (int)Math.Floor(v.Exp / 2.0));
        return Round34((Int128)root, exp, sticky: !exact, mode);
    }

    /// <summary>The value as a <see cref="double"/> (the float-context bridge, e.g. exponentiation) — the
    /// CORRECTLY-ROUNDED double, through the ONE scaled→double conversion (the former
    /// <c>(double)Sig * Math.Pow(10, Exp)</c> rounded twice over an inexact power and overshot at scale 25,
    /// independently of the emit lane's sibling defect).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public double ToDouble() => IsNaN ? double.NaN : IsInfinite ? (Sig < 0 ? double.NegativeInfinity : double.PositiveInfinity) : CobolFloat.ScaledToDouble(Sig, -Exp);

    /// <summary>The CORRECTLY-ROUNDED binary32 of this value in one rounding — <see cref="CobolFloat.ScaledToSingle"/>,
    /// never <see cref="ToDouble"/> narrowed.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public float ToSingle() => IsNonFinite ? (float)ToDouble() : CobolFloat.ScaledToSingle(Sig, -Exp);

    /// <summary>The text image of an SDIDI intermediate used as an intrinsic function's returned value in a
    /// string context (DA2). An SDIDI carries its own exponent, so the fixed-point scale is <c>-Exp</c>; routing
    /// through <see cref="NumericText.FormatFunctionText"/> rather than formatting here keeps ONE rendering rule for
    /// a function result, whichever arithmetic mode produced it (§2023:8.8.1.5 vs native, ISO §2023:15.4.1).</summary>
    [GeneratedCodeCallable]
    public string ToFunctionText(bool deSign = false, bool commaMode = false) =>
        IsNonFinite ? CobolFloat.Display(ToDouble()) : NumericText.FormatFunctionText(Sig, -Exp, deSign, commaMode);

    // ── 34-digit rounding core ───────────────────────────────────────────────────────────────────────────────

    private static CobolDec Round34(Int128 sig, int exp, bool sticky, CobolRounding mode)
    {
        bool negative = sig < 0;
        UInt128 mag = DecUnscaled.UAbs(sig);
        return Round34Wide(0, mag, negative, exp, mode, extraSticky: sticky);
    }

    /// <summary>Reduce a 256-bit magnitude (<paramref name="hi"/>:<paramref name="lo"/>) to a ≤34-digit SDIDI
    /// significand: drop digits until in range (<see cref="DecUnscaled.DropDigits"/>, never more than the magnitude's bit length proves
    /// it has beyond 34), capturing the LAST dropped digit (the round digit) and whether any earlier dropped digit was
    /// nonzero (sticky); then apply the INTERMEDIATE ROUNDING mode (§2023:11.9.11 — PROHIBITED ⇒ size error when anything
    /// was dropped).</summary>
    internal static CobolDec Round34Wide(UInt128 hi, UInt128 lo, bool negative, int exp, CobolRounding mode,
        bool extraSticky = false, bool jam = false)
    {
        bool sticky = extraSticky;
        int roundDigit = 0;
        (hi, lo) = DecUnscaled.DropTo34(hi, lo, ref exp, ref roundDigit, ref sticky);
        Int128 sig = (Int128)lo;
        bool inexact = roundDigit != 0 || sticky;
        if (inexact && jam)
        {
            // ROUND-TO-ODD (see FromWideToOdd): keep the truncated magnitude if its last digit is odd, else the
            // next one up. Neither neighbour lies ON a coarser rounding boundary (a multiple of 10 is even), so any later
            // rounding to ≤ 32 digits, in any mode, sees the exact value on the same side of every boundary.
            if (sig % 2 == 0) sig++;
            if (sig == (Int128)DecUnscaled.Limit34) { sig /= 10; exp++; }
        }
        else if (inexact)
        {
            // §2023:11.9.11.2 GR3d: PROHIBITED + not exactly representable in SDIDI form ⇒ EC-SIZE-TRUNCATION, results
            // undefined. The level-3 NAME travels with the raise: a >>TURN EC-SIZE program
            // selecting on EXCEPTION-STATUS saw the default EC-SIZE-OVERFLOW here.
            if (mode == CobolRounding.Prohibited)
                throw CobolSizeError.ProhibitedIntermediate();
            // Every other mode is the ONE rounding decision: this walk was its own copy of the table and
            // rounded every mode but TRUNCATION and NEAREST-EVEN as NEAREST-AWAY-FROM-ZERO. Every caller passes the
            // INTERMEDIATE ROUNDING mode (§2023:11.9.11.1: NEAREST-AWAY-FROM-ZERO, NEAREST-EVEN, PROHIBITED or TRUNCATION,
            // each of which the old walk already rounded right) or TRUNCATION with the round-to-odd jam, never a
            // statement's ROUNDED MODE, so the directed-mode arms were latent and no program's output changed.
            if (RoundingRule.BumpsOnDigit(mode, negative, sig % 2 != 0, roundDigit, sticky)) sig++;
            if (sig == (Int128)DecUnscaled.Limit34) { sig /= 10; exp++; }   // 999…9 rounded up → 100…0 × 10
        }
        return Clamp(negative ? -sig : sig, exp, mode);
    }

    // decimal128 range bounds (ISO §2023:8.8.1.5.2 NOTE 2): largest |value| 9.999…9E+6144 (34 nines), smallest
    // positive nonzero (subnormal) 1.0E−6176.
    internal const int MaxAdjustedExp = 6144;
    internal const int MinExp = -6176;

    /// <summary>The largest exponent a decimal128 value is held at, a 34-digit significand's last digit at 10^(6144 − 33):
    /// the ceiling on a ZERO's exponent, as <see cref="MinExp"/> is its floor.</summary>
    private const int MaxExp = MaxAdjustedExp - 33;

    /// <summary>⛔ ZERO, HELD AT THE PLACES ITS OPERATION FORMED (numeric design D2;
    /// CONFORMANCE.md DOC-A.1-123): <paramref name="exp"/> brought inside the decimal128 exponent range. A zero result keeps
    /// its exponent like every other value — ISO §2023:8.8.1.5.3 performs the operations as ISO/IEC 60559 5.4.1 does, whose
    /// exact results take the preferred exponent, a zero's included — so <see cref="FractionDigits"/> reads the same places
    /// for `0.000 + 2.5` as for `0.001 + 2.5`. Every arm that forms a zero comes here: the rounding funnel
    /// (<see cref="Clamp"/>), a sum with a zero operand, a zero dividend, a power of zero and a zero subsidiary quotient.
    /// Before it the funnel returned every zero at exponent 0, and a value's precision depended on whether it was zero.</summary>
    internal static CobolDec Zero(long exp) => new(0, (int)Math.Clamp(exp, MinExp, MaxExp));

    /// <summary>The §2023:8.8.1.5.2 GR2 decimal128 range check, applied by the ONE rounding funnel to every operation
    /// result: a value whose adjusted exponent exceeds +6144 raises the size error condition with
    /// EC-SIZE-OVERFLOW; a value below the smallest subnormal quantum (10^−6176) re-rounds onto that quantum
    /// (the IEC 60559 subnormal range) under the INTERMEDIATE ROUNDING mode — a nonzero value that rounds to
    /// zero there is too small to be contained and raises EC-SIZE-UNDERFLOW.</summary>
    internal static CobolDec Clamp(Int128 sig, int exp, CobolRounding mode)
    {
        if (sig == 0) return Zero(exp);
        if (DecUnscaled.DigitCount(DecUnscaled.UAbs(sig)) + exp - 1 > MaxAdjustedExp)
            throw CobolSizeError.Overflow("standard-decimal intermediate exceeds the decimal128 range "
                + "(ISO §2023:8.8.1.5.2 GR2)");
        if (exp < MinExp)
        {
            // Re-round onto the 10^−6176 quantum (drop exp − MinExp digits with the true remainder).
            var (q, rem, den) = DecUnscaled.DivRemPow10(sig, MinExp - exp);
            // Under INTERMEDIATE ROUNDING IS PROHIBITED the below-range re-round is still r2's TOO-SMALL
            // condition — EC-SIZE-UNDERFLOW, never §2023:14.7.4.3 GR7's inexact-transfer TRUNCATION.
            // ⚠ THE SCOPE OF THAT RULE IS THIS RE-ROUND, AND ONLY IT. It gives one name to one
            // OUT-OF-RANGE condition; it does not make EC-SIZE-TRUNCATION unreachable under PROHIBITED. An
            // in-range intermediate that simply cannot be held exactly in 34 digits is a different physical
            // condition and §2023:11.9.11.2 GR3d REQUIRES the truncation name for it ("If the PROHIBITED phrase is
            // specified and an intermediate value cannot be represented exactly in SDIDI form, the
            // EC-SIZE-TRUNCATION exception condition is set to exist" — cite.py-verified), which is what
            // Round34Wide raises above. The transcendental development reaches that arm on its first inexact
            // step, so `0.5 ** 600000` under PROHIBITED reports EC-SIZE-TRUNCATION and never gets far enough
            // to be out of range — correct, and not a breach of the rule this comment states.
            if (mode == CobolRounding.Prohibited && rem != 0)
                throw CobolSizeError.Underflow("standard-decimal intermediate is below the decimal128 range "
                    + "(ISO §2023:8.8.1.5.2 GR2; INTERMEDIATE ROUNDING IS PROHIBITED)");
            Int128 r = DecUnscaled.RoundFromRemainder(q, rem, den, mode);
            if (r == 0)
                throw CobolSizeError.Underflow("standard-decimal intermediate is below the decimal128 range "
                    + "(ISO §2023:8.8.1.5.2 GR2)");
            return new CobolDec(r, MinExp);
        }
        return new CobolDec(sig, exp);
    }
}
