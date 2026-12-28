// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Intrinsics;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// An exact native value, whatever carried it (docs/conformance DOC-A.1-123): an exact
/// wide value at a scale (a scaled <see cref="Int128"/> value, an unsigned 16-byte container, an expression of 39 to 77 digits on
/// <see cref="CobolWide"/>), an SDIDI value (<c>significand × 10^exponent</c>, read exactly at its own exponent), or (only where the
/// 256-bit form fails) an arbitrary-precision integer at a scale (<see cref="CobolBig"/>). A binary64 reaches here as its exact
/// expansion (<see cref="FromBinary64"/>, a float item's content) or through its shortest round-trip decimal (an engine approximation).
/// Two consumers take it:
/// <list type="bullet">
///   <item>the bodies that evaluate a function under native arithmetic on the SDIDI lane (the <c>…Exact</c> bodies of the function families), which form
///         the value of the function's equivalent arithmetic expression from these exact values and round it once into the
///         returned-value carrier;</item>
///   <item>the native arithmetic expression in which an exact intermediate meets an SDIDI-carried operand (a floating-point
///         literal, a power, a function's SDIDI value) or leaves the 77 digits of the wide form. The
///         wide value's scale is the compiler's and the SDIDI value's is a run-time fact, so their sum, difference or product has a
///         scale only the run time knows: it is this value (<see cref="Add"/>, <see cref="Sub"/>, <see cref="Mul"/>, <see cref="Negate"/>,
///         <see cref="DivTruncated"/>, <see cref="Pow"/>), and the compiler carries it as <c>NumX.Exact</c>, settled like a nested
///         product: rounded once into a fixed-point resultant (<see cref="ToUnscaled"/>), compared exactly by a relation
///         (<see cref="Compare"/>), lowered to the SDIDI by round-to-odd where a consumer has no exact form (<see cref="Image"/>).</item>
/// </list>
/// <para>why (ISO/IEC 1989:2023 §2023:8.8.1.3: native arithmetic is "an implementor-defined method of evaluating an arithmetic
/// expression, an arithmetic statement, … and all integer and numeric functions"; §2023:15.4.1: "When native arithmetic is in effect and
/// an equivalent arithmetic expression is specified, the value returned is an implementor-defined approximation of the value of
/// that expression"). For that latitude WiseOwl COBOL follows GnuCOBOL, and GnuCOBOL 3.2.0 evaluates these from the
/// exact values (<c>cob_decimal</c>, an arbitrary-precision integer at a scale) at every size. An SDIDI that took each wide value as its
/// 34-digit image and rounded every step would answer 10^10 for <c>VARIANCE (P, P - 1)</c> of a 39-digit P, where the value is 0.25, and
/// leave the 34-digit residue of P² in <c>(P * FUNCTION NUMVAL ("1")) ** 2 / P - P</c> (99001 for 0).</para>
/// <para>Three forms are tried in order, and the third (arbitrary precision) only where the first fails. The work is tried on the 256-bit form
/// (<see cref="TryAt"/> and the <c>Try…</c> operations of <see cref="CobolWide"/>) and, where a step leaves its range, formed
/// exactly by <see cref="CobolBig"/>; a result that fits the 256-bit form again returns to it, so the fast path has no new
/// code. The published bound is the SDIDI's range: <c>|value| &lt; 10^6145</c> (EC-SIZE-OVERFLOW past it, ISO §2023:14.7.5 5)); the length of a
/// value's digits is no size error (<see cref="CobolBig"/>). A comparison never needs more: <see cref="Compare"/> is exact for every pair.</para>
/// <para>It carries its precision: the fraction digits its operands carry, which a nested
/// quotient above it reads (<see cref="ImageWithPrecision"/>) and which is not its scale when an operand is a nested quotient held
/// with guard digits. The operations carry it by the rules <see cref="CobolDecWithPrecision"/> applies: the larger for a sum or
/// difference, the sum for a product, the same for a negation.</para>
/// </summary>
[GeneratedCodeCallable]
public readonly struct CobolExact
{
    private readonly CobolWide _wide;
    private readonly int _scale;
    private readonly CobolDec _dec;
    private readonly bool _sdidi;
    private readonly CobolBig _big;
    private readonly bool _isBig;
    private readonly int _precision;
    private readonly double _binary64;
    private readonly bool _isApproximation;
    private readonly bool _isFloatContent;
    private readonly FloatKind _kind;
    private readonly bool _isNegativeZero;

    private CobolExact(CobolWide wide, int scale, int precision) => (_wide, _scale, _precision) = (wide, scale, precision);

    private CobolExact(CobolDec dec, int precision) => (_dec, _sdidi, _precision) = (dec, true, precision);

    private CobolExact(CobolDec dec, int precision, double approximation) =>
        (_dec, _sdidi, _precision, _binary64, _isApproximation) = (dec, true, precision, approximation, true);

    /// <summary><paramref name="expansion"/>, the exact expansion of <paramref name="binary64"/>, marked as that binary64's content
    /// (<see cref="FromBinary64"/>).</summary>
    private CobolExact(CobolExact expansion, double binary64, FloatKind kind)
    {
        this = expansion;
        (_binary64, _isFloatContent, _kind) = (binary64, true, kind);
    }

    private CobolExact(CobolBig big, int precision) => (_big, _isBig, _precision) = (big, true, precision);

    /// <summary>A result of the arbitrary-precision form on the 256-bit form again when its integer fits it: the third form holds only
    /// what the first cannot. A working value (<see cref="Working"/>) stays on it, so that every step of the body that formed it is
    /// range-free, not just those the 256-bit form cannot do.</summary>
    private static CobolExact Of(CobolBig big, int precision) =>
        !big.Working && big.TryToWide(out CobolWide wide) ? new(wide, big.Scale, precision) : new(big, precision);

    /// <summary>This value as a working value: the operand of a body whose intermediate numbers are not values of the
    /// program, VARIANCE's <c>n·Σdᵢ² − (Σdᵢ)²</c> (n² times the variance) and PRESENT-VALUE's <c>(1 + rate)^n</c> (the value's divisor),
    /// and so may pass the 10^6145 a program's value is held to while the result they form is in range. Every <see cref="Add"/>,
    /// <see cref="Sub"/>, <see cref="Mul"/>, <see cref="Negate"/> and <see cref="Pow"/> it takes part in is formed on the arbitrary-precision
    /// form and has no range (<see cref="CobolBig.Working"/>); the one <see cref="Quotient"/> that closes the body
    /// returns the SDIDI value, which its consumer range-checks as it does every value.</summary>
    internal CobolExact Working() => new(AsBig().AsWorking(), _precision);

    /// <summary>This value on the arbitrary-precision form, at its own scale.</summary>
    private CobolBig AsBig() => IsNaN ? throw NoExactValue(_isFloatContent ? _binary64 : double.NaN) : _isBig ? _big : _sdidi ? CobolBig.FromDec(_dec) : CobolBig.From(_wide, _scale);

    /// <summary>A scaled <see cref="Int128"/> value (the native lane's exact carrier) at its scale; <paramref name="precision"/> the
    /// fraction digits its operands carry when they are not the scale (a nested quotient's guard digits are not among them).</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="precision">The number of fraction digits the value counts with in a nested division, or null for
    /// <paramref name="scale"/>.</param>
    [GeneratedCodeCallable]
    public static CobolExact From(Int128 unscaled, int scale, int? precision = null) =>
        new(CobolWide.From(unscaled), scale, precision ?? scale);

    /// <summary>The content of a signed fixed-point item as an argument of a selection (MAX, MIN, an odd MEDIAN), its sign over a zero
    /// included (<see cref="IsNegativeZero"/>): <paramref name="image"/> decoded once, through the checked sending read. The selection returns
    /// "the content of the argument-1" (§2023:15.59.4 RV1, §2023:15.63.4 RV1), so the value it returns whole carries that sign to a MOVE's
    /// receiver. Every operation forms a new value without it, and a comparison never reads it: "Zero is considered a unique value
    /// regardless of the sign" (§2023:8.8.4.2.4).</summary>
    /// <param name="image">The characters of the item's storage.</param>
    /// <param name="scale">The number of fraction digits of the item.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromContent(string image, int scale, in NumProfile item)
    {
        Int128 value = NumericImage.ParseImageSending(image, item);
        return value == 0 && ZonedImage.ImageIsNegative(image, item) ? NegativeZero(scale) : From(value, scale);
    }

    /// <summary>A zero whose sign is negative: the content of a literal written <c>-0</c>, or of an item that holds one.</summary>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    [GeneratedCodeCallable]
    public static CobolExact NegativeZero(int scale) => new(From(0, scale));

    private CobolExact(CobolExact zero)
    {
        this = zero;
        _isNegativeZero = true;
    }

    /// <summary>Is this the content of an item or a literal that is a negative zero (<see cref="FromContent"/>; a floating-point item's by its
    /// sign bit)? Its algebraic <see cref="Sign"/> is 0.</summary>
    internal bool IsNegativeZero => _isNegativeZero || (_isFloatContent && _binary64 == 0 && double.IsNegative(_binary64));

    /// <summary>An unsigned 16-byte container's value at its scale. A distinct name, not an overload of <see cref="From"/>: a
    /// <c>ulong</c> converts implicitly to both <see cref="Int128"/> and <see cref="UInt128"/> (CS0121).</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromUnsigned(UInt128 unscaled, int scale) => new(CobolWide.FromUnsigned(unscaled), scale, scale);

    /// <summary>An exact wide intermediate (an expression of 39 to 77 digits) at its compile-time scale, with its precision as
    /// <see cref="From"/>.</summary>
    /// <param name="value">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="precision">The number of fraction digits the value counts with in a nested division, or null for
    /// <paramref name="scale"/>.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromWide(CobolWide value, int scale, int? precision = null) => new(value, scale, precision ?? scale);

    /// <summary>An SDIDI value exactly: its significand at its own exponent, nothing rounded; its precision the compiler's when it
    /// knows one, else the fraction digits the value is held at (<see cref="CobolDecWithPrecision.Own"/>).</summary>
    /// <param name="value">The value.</param>
    /// <param name="precision">The number of fraction digits the value counts with in a nested division, or null for those
    /// it is held at.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromDec(CobolDec value, int? precision = null)
    {
        return value.IsNonFinite ? NonFinite(value.ToDouble()) : new(value, precision ?? CobolDec.FractionDigits(value));
    }

    /// <summary>An SDIDI value whose precision only the run time knows, in the spelling that carries it.</summary>
    /// <param name="value">The value.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromDec(CobolDecWithPrecision value) => FromDec(value.Value, value.Precision);

    /// <summary>A float item's content, exactly: the binary64's own value <c>m × 2^e</c> written out in full (0.1 is
    /// its 55-place expansion, DP = 2.5E+40 the 41-digit integer 25000000000000000155002161260194579873792) not the SDIDI's 34-digit
    /// rounding of it (§2023:8.8.1.5.1 leaves that conversion to the implementor). MAX, MIN and an odd MEDIAN return "the content of the
    /// argument" (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), and a list that mixes a float item with a fixed-point one selects among exact
    /// values. A NaN and an infinity are contents too (<see cref="IsNonFinite"/>): <c>MAX (I W)</c> over an infinite I returns I, as
    /// <c>MAX (I F)</c> of two float items does. Neither has digits, so each stays the binary64 it is: it is ordered as one
    /// (<see cref="Compare"/>), an operation over it is a binary64 one (<see cref="TryBinary64Operands"/>), and only a use that needs an
    /// exact value refuses it (<see cref="AsBig"/>). An infinite operand of standard-decimal arithmetic is that intermediate's
    /// own infinity (<see cref="CobolDec.FromBinary64"/>).
    /// <para><paramref name="kind"/> is the item's: the selected content is stored in a fixed-point receiver as the item's own MOVE stores it
    /// (<see cref="ToUnscaled"/>).</para></summary>
    /// <param name="value">The content of the floating-point item.</param>
    /// <param name="kind">The floating-point format the value comes from.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromBinary64(double value, FloatKind kind = FloatKind.Long) => double.IsFinite(value) ? new(Expansion(value), value, kind) : NonFinite(value);

    /// <summary>The kind of this value as an operand of a binary64 operation (<see cref="FloatKinds.OfOperation"/>): a float item's content its own, any other
    /// value the neutral one.</summary>
    internal FloatKind Kind => _isFloatContent ? _kind : FloatKind.Approximation;

    /// <summary>The result of a binary64 operation over exact operands (<see cref="TryBinary64Operands"/>): a finite value or a NaN as
    /// itself, and an infinity as itself when an operand already was one. An infinity two finite operands reach has left the
    /// intermediate's range, EC-SIZE-OVERFLOW (§2023:14.7.5 case 5; docs/conformance DOC-A.1-179).</summary>
    private static CobolExact OfBinary64Operation(double value, bool infiniteOperand, FloatKind kind)
    {
        if (!infiniteOperand && double.IsInfinity(value))
            throw CobolSizeError.Overflow("a binary64 operation over finite operands exceeds the intermediate's range (ISO §2023:14.7.5 case 5)");
        return FromBinary64(value, kind);
    }

    /// <summary>Is this an infinity (<see cref="IsNonFinite"/>)?</summary>
    private bool IsInfinite => _isFloatContent && double.IsInfinity(_binary64);

    /// <summary>A standard floating-point item as an operand of an exact sum (docs/conformance/7/DOC-A.1-123.md): ADD and SUBTRACT carry "enough
    /// places … so as not to lose any significant digits" unless an operand has one of the usages §2023:14.9.2.4 GR4 lists, and
    /// FLOAT-BINARY-32 and FLOAT-BINARY-64 are not among them. The value is the item's exact expansion as <see cref="FromBinary64"/> gives it,
    /// but a plain exact value: it does not own the operation, so the sum is formed from every digit and never in binary64. A NaN or an
    /// infinity has no digits to keep; it stays the binary64 it is and the sum over it is the binary64 one
    /// (<see cref="IsNonFinite"/>).</summary>
    /// <param name="value">The content of the floating-point item.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromStandardFloat(double value) => double.IsFinite(value) ? Expansion(value) : NonFinite(value);

    /// <summary>A function's value as an operand of an exact sum. A function has no usage, so §2023:14.9.2.4 GR4 applies to it whatever its
    /// arguments are. A float item's content (ABS, MAX, MIN, an odd MEDIAN) is the value its kind converts to for a fixed-point resultant
    /// (<see cref="DecimalValue"/>), and the expansion of its binary64 for a floating-point one. An engine's approximation is the shortest decimal it
    /// already is, and the expansion of its binary64 for a binary floating-point resultant: there the binary64 is the value the receiver can hold,
    /// and its decimal, truncated, sits one binary64 below it.</summary>
    /// <param name="resultants">The resultants the sum is formed for.</param>
    [GeneratedCodeCallable]
    public CobolExact AsSumOperand(SumResultants resultants) =>
        _isApproximation ? resultants == SumResultants.BinaryFloat ? FromStandardFloat(_binary64) : this
        : !_isFloatContent ? this
        : resultants == SumResultants.FixedPoint ? DecimalValue : FromStandardFloat(_binary64);

    /// <summary>Is this the NaN or the infinity a floating-point item holds? It has no exact form, and a sum, a transfer or a conversion of it
    /// is the binary64's own.</summary>
    internal bool IsNonFinite(out double binary64)
    {
        binary64 = _binary64;
        return _isFloatContent && !double.IsFinite(_binary64);
    }

    private static CobolExact NonFinite(double value) => new(new CobolExact(CobolDec.NaN, 0), value, FloatKind.Long);

    /// <summary>Has this value no exact form: the NaN or the infinity (<see cref="IsNonFinite"/>) of a float item, or the
    /// approximation a function's NaN is?</summary>
    internal bool IsNaN => _sdidi && _dec.IsNaN;

    /// <summary>Is this a NaN, as against the infinity <see cref="IsNaN"/> also takes in?</summary>
    internal bool IsNotANumber => IsNaN && !double.IsInfinity(_binary64);

    /// <summary>An infinity where a body forms its value from exact ones is farther from zero than any of them, EC-SIZE-OVERFLOW; a NaN is
    /// EC-DATA-INCOMPATIBLE, a fatal condition and no size error, so a SIZE
    /// ERROR phrase does not take it; with checking for it off the run unit ends (§2023:14.6.13.1.3 GR8: the implementor defines
    /// whether execution continues).</summary>
    private static Exception NoExactValue(double binary64)
    {
        if (double.IsInfinity(binary64))
            return CobolSizeError.Overflow("an infinite floating-point operand where an exact numeric value is needed (ISO §2023:14.7.5)");
        const string detail = "a NaN floating-point operand where an exact numeric value is needed (ISO §2023:14.6.13.2)";
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, detail);
        return new CobolImplementorFatalException(detail);
    }

    /// <summary>The leading <paramref name="kept"/> digits (at most 38) of a finite nonzero binary64's exact expansion: the signed significand (all
    /// the digits of a shorter expansion), the power of ten of its last digit, and whether any digit below it is nonzero.</summary>
    internal static (Int128 Significand, int Exponent, bool Sticky) LeadingDigits(double value, int kept)
    {
        CobolExact x = Expansion(value);
        if (x._isBig) return x._big.LeadingDigits(kept);
        var (negative, hi, lo) = x._wide.Parts;
        int exponent = -x._scale, roundDigit = 0;
        bool sticky = false;
        (_, lo) = DecUnscaled.DropTo(kept, hi, lo, ref exponent, ref roundDigit, ref sticky);
        return (negative ? -(Int128)lo : (Int128)lo, exponent, sticky || roundDigit != 0);
    }

    /// <summary>The exact expansion <c>m × 2^e</c> of a finite binary64, unmarked (<see cref="FromBinary64"/> marks it).</summary>
    private static CobolExact Expansion(double value)
    {
        if (value == 0) return From(0, 0);
        var (negative, mantissa, exponent) = CobolBig.SplitBinary64(value);
        // The 256-bit form first: m × 2^e is the integer m << e (mantissa below 2^53, so e up to 203), m × 5^k at scale k for e = -k
        // while the product fits, and only a binary64 whose expansion is wider (a tiny magnitude: k past 87) is formed on the third form.
        if (exponent >= 0 && exponent <= 203)
        {
            UInt128 low = (UInt128)mantissa, high = 0;
            if (exponent >= 128) { high = low << (exponent - 128); low = 0; }
            else if (exponent > 0) { high = low >> (128 - exponent); low <<= exponent; }
            return new(CobolWide.FromParts(negative, high, low), 0, 0);
        }
        if (exponent < 0 && CobolWide.TryPow(CobolWide.From(5), -(long)exponent, out CobolWide power)
            && CobolWide.TryMul(CobolWide.FromUnsigned((UInt128)mantissa), power, out CobolWide product))
            return new(negative ? CobolWide.Negate(product) : product, -exponent, -exponent);
        CobolBig big = CobolBig.FromBinary64(value);
        return Of(big, Math.Max(0, big.Scale));
    }

    /// <summary>An engine's approximation on the exact lane: a function's binary64 returned value (EXP10 (-6)) beside
    /// a float item in a selection list. Its value is its shortest round-trip decimal (<see cref="CobolDec.FromApproximation"/>, the value a
    /// fixed-point receiver lands), and the exact value remembers the binary64 it came from, so a binary64 receiver lands that double
    /// and not the truncation of its decimal (0.1 truncated sits one binary64 below the double that spelled it). Only a selection returns it
    /// whole; every operation forms a new value without the memory.</summary>
    /// <param name="value">The value a function returned.</param>
    [GeneratedCodeCallable]
    public static CobolExact FromApproximation(double value)
    {
        if (double.IsInfinity(value)) return NonFinite(value);   // an infinite argument's: no decimal names it, so it is the binary64 it is
        CobolDec dec = CobolDec.FromApproximation(value);
        return new(dec, CobolDec.FractionDigits(dec), value);
    }

    /// <summary>The binary64 this value is the approximation of, when it is one (<see cref="FromApproximation"/>).</summary>
    internal bool TryApproximation(out double approximation)
    {
        approximation = _binary64;
        return _isApproximation;
    }

    /// <summary>Is this value a binary64, and which: a float item's content (<see cref="FromBinary64"/>) or an engine's
    /// approximation (<see cref="FromApproximation"/>), carried whole through a selection (MAX, MIN and an odd MEDIAN return "the content of
    /// the argument", §2023:15.59.4 RV1, §2023:15.63.4 RV1) and a negation. Which argument a selection returns is a run-time fact, so a body
    /// whose evaluation turns on an operand's kind (an even MEDIAN's mean, §2023:15.61.4 RV2, docs/conformance DOC-A.1-92b) reads it here,
    /// from the value, never from a compile-time list of the written arguments' kinds. Every other operation forms a new value without it.</summary>
    internal bool TryBinary64(out double binary64)
    {
        binary64 = _binary64;
        return _isApproximation || _isFloatContent;
    }

    /// <summary>Is this value a float item's content (<see cref="FromBinary64"/>, or a negation of one), as against an engine's
    /// approximation (<see cref="FromApproximation"/>)? The compile-time lane keys the evaluation of an arithmetic expression on the same
    /// kind: a float item owns the operation (<c>F + M</c> is binary64), while an approximation beside fixed-point operands is
    /// lifted to its shortest decimal and the expression stays exact.</summary>
    internal bool IsFloatContent => _isFloatContent;

    /// <summary>This value as the binary64 a binary64 evaluation reads it as: the double a float item's content or an approximation
    /// is, else the value rounded to the nearest binary64 (<see cref="FloatResultant.FromExact"/>, as the float lane converts a
    /// fixed-point operand).</summary>
    internal double AsBinary64() =>
        _isApproximation || _isFloatContent ? _binary64 : FloatResultant.FromExact(this, CobolRounding.NearestEven, single: false);

    /// <summary>Has this value a binary64 to enter a product, a quotient or a power as (<paramref name="binary64"/>, <see cref="AsBinary64"/>)? False
    /// for a finite value outside binary64's range: a nonzero one that rounds to zero, or one that rounds to an infinity.</summary>
    internal bool HasBinary64(out double binary64)
    {
        binary64 = AsBinary64();
        return _isApproximation || _isFloatContent || (binary64 != 0 || Sign == 0) && double.IsFinite(binary64);
    }

    /// <summary>The result of a binary64 evaluation, in its kind (docs/conformance DOC-A.1-92b): a value derived
    /// from a float item's content is itself a binary64's content (<see cref="FromBinary64"/>);
    /// one derived from engine approximations alone is an approximation (<see cref="FromApproximation"/>), the kind <c>IntrinsicCarrierRules.Binary64ResultIsApproximation</c> predicts at bind time for a call whose
    /// arguments the binder can see. A selection's returned item is a run-time fact (<see cref="TryBinary64"/>), so a body reads it
    /// from the values and forms the kind here.</summary>
    internal static CobolExact OfBinary64Result(double value, FloatKind kind) =>
        kind == FloatKind.Approximation ? FromApproximation(value) : FromBinary64(value, kind);

    /// <summary>The operands of a binary64 operation: a float item owns the operation it takes part in, so
    /// <c>MAX (F M2) + M</c> is evaluated in binary64 exactly as <c>F + M</c> is, when MAX selected F's content, a run-time fact the
    /// compiler cannot see (<see cref="TryBinary64"/>). False when neither operand is a float item's content: the operation is then
    /// exact, an approximation beside fixed-point operands being its shortest decimal.</summary>
    private static bool TryBinary64Operands(CobolExact a, CobolExact b, out double x, out double y)
    {
        (x, y) = (0, 0);
        if (!IsBinary64Operation(a, b)) return false;
        (x, y) = (a.AsBinary64(), b.AsBinary64());
        return true;
    }

    /// <summary>Does a float item's content own the operation of <paramref name="a"/> and <paramref name="b"/> (<see cref="TryBinary64Operands"/>)?</summary>
    private static bool IsBinary64Operation(CobolExact a, CobolExact b) => a._isFloatContent || b._isFloatContent;

    /// <summary>The magnitude of a finite value as an integer of at most 128 bits at its scale, for a consumer that rounds it itself
    /// (<see cref="FloatResultant.FromExact"/>), or false: a wider value is <see cref="BinaryMagnitude"/>'s.</summary>
    internal bool TryMagnitude(out UInt128 magnitude, out int scale)
    {
        (magnitude, scale) = (0, Scale);
        if (_isBig) return false;
        if (_sdidi)
        {
            magnitude = DecUnscaled.UAbs(_dec.Sig);
            return true;
        }
        (_, UInt128 high, magnitude) = _wide.Parts;
        return high == 0;
    }

    /// <summary>The binary64-rounding questions of a magnitude past 128 bits (<see cref="TryMagnitude"/>), on the arbitrary-precision form: they
    /// compare it, multiplied by a power of two, with a binary64 multiplied by a power of ten, which the 256-bit form cannot hold.</summary>
    internal CobolBig.Binary64Magnitude BinaryMagnitude() => AsBig().Magnitude();

    /// <summary>The value in the arbitrary-precision form, every digit of it, for a consumer that rounds it itself
    /// (<c>FloatEdit.FormatFloatStoreExact</c>).</summary>
    internal CobolBig EveryDigit => AsBig();

    /// <summary>The algebraic sign: −1, 0 or +1.</summary>
    internal int Sign => IsInfinite ? Math.Sign(_binary64) : _isBig ? _big.Sign : _sdidi ? Int128.Sign(_dec.Sig) : _wide.Sign;

    /// <summary>The scale this value is exact at (negative for an integer with trailing zeros: an SDIDI's positive exponent).</summary>
    internal int Scale => _isBig ? _big.Scale : _sdidi ? -_dec.Exp : _scale;

    /// <summary>The value as the SDIDI: an SDIDI as itself, a wide or arbitrary-precision value lowered by round-to-odd
    /// (<see cref="CobolWide.ToDec"/>), so that whatever rounds it next, in any mode, sees the exact value on the same side of every
    /// boundary: the lowering of an exact value a consumer with no exact form takes (<c>NumericRenderer.LowerWide</c>) and the operand
    /// of an SDIDI body. A nonzero value nearer to zero than every SDIDI value is that rounding too, the least magnitude the SDIDI has: it is
    /// inside the range of a native intermediate, which has no bound toward zero (docs/conformance DOC-A.1-179).</summary>
    [GeneratedCodeCallable]
    public CobolDec Image => IsNonFinite(out double binary64) ? CobolDec.OfNative(binary64, CobolRounding.Truncation)
        : _sdidi ? _dec
        : Scale > -CobolDec.MinExp && AsBig().IsBelowSdidi ? new CobolDec(Sign, CobolDec.MinExp)
        : _isBig ? _big.ToDec(CobolRounding.Truncation, jam: true) : _wide.ToDec(_scale);

    /// <summary><see cref="Image"/> with the precision this value carries: the dividend or divisor of a nested native quotient
    /// (<c>CobolDecWithPrecision.DivTruncatedToOdd</c>), whose working scale is read from it.</summary>
    [GeneratedCodeCallable]
    public CobolDecWithPrecision ImageWithPrecision => new(Image, _precision);

    /// <summary>A float item's content as the item's own DISPLAY shows it (<see cref="CobolFloat.Display(double)"/>), or false for a value that is none.</summary>
    internal bool TryContentText(out string text)
    {
        text = !_isFloatContent ? "" : _kind == FloatKind.Short ? CobolFloat.Display((float)_binary64) : CobolFloat.Display(_binary64);
        return _isFloatContent;
    }

    /// <summary>The value as binary64, through <see cref="Image"/> (as every exact value reaches the float lane).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public double ToDouble() => IsNonFinite(out double binary64) ? binary64 : Image.ToDouble();

    /// <summary>The native sum: exact on the wide form at the operands' common scale (the larger of the scales
    /// each is exact at, <see cref="TryAt"/>), else exact on the arbitrary-precision form (<see cref="CobolBig.Add"/>), never the
    /// 34-digit images, whose cancellation would leave their rounding residue (<c>(P + 1.0E-50) - P</c> of a 39-digit P would store
    /// -999.0000 for 0.0000); the larger precision.</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable]
    public static CobolExact Add(CobolExact a, CobolExact b) => Additive(a, b, subtract: false);

    /// <summary>The native difference, as <see cref="Add"/>.</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable]
    public static CobolExact Sub(CobolExact a, CobolExact b) => Additive(a, b, subtract: true);

    private static CobolExact Additive(CobolExact a, CobolExact b, bool subtract)
    {
        if (TryBinary64Operands(a, b, out double x, out double y)) return OfBinary64Operation(subtract ? x - y : x + y, a.IsInfinite || b.IsInfinite, FloatKinds.OfOperation(a.Kind, b.Kind));
        int precision = Math.Max(a._precision, b._precision);
        int scale = Math.Max(a.Scale, b.Scale);
        if (a.TryAt(scale, out CobolWide left) && b.TryAt(scale, out CobolWide right)
            && CobolWide.TryAdd(left, subtract ? CobolWide.Negate(right) : right, out CobolWide sum))
            return new(sum, scale, precision);
        return Of(CobolBig.Add(a.AsBig(), b.AsBig(), subtract), precision);
    }

    /// <summary>The native product: exact on the wide form at the sum of the operands' own scales (an
    /// SDIDI value with a positive exponent at its negative one, so <c>P * 1.0E40</c> is the 40-digit <c>P × 10</c> at scale −39), else
    /// the exact product on the arbitrary-precision form, so <c>(A * B) ** 2</c> and <c>(A * B) * (A * B)</c> are one value; the sum of
    /// the precisions.</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable]
    public static CobolExact Mul(CobolExact a, CobolExact b)
    {
        if (IsBinary64Operation(a, b)) return OfBinary64Operation(CobolFloat.Multiply(a, b, SizeChecks.None), a.IsInfinite || b.IsInfinite, FloatKinds.OfOperation(a.Kind, b.Kind));
        int precision = Places((long)a._precision + b._precision);
        if (a.TryAt(a.Scale, out CobolWide left) && b.TryAt(b.Scale, out CobolWide right)
            && CobolWide.TryMul(left, right, out CobolWide product))
            return new(product, a.Scale + b.Scale, precision);
        return Of(CobolBig.Mul(a.AsBig(), b.AsBig()), precision);
    }

    /// <summary>The nested native quotient (DOC-A.1-123): the quotient truncated at the working scale
    /// <see cref="CobolNum.NestedQuotientScale"/> derives from <paramref name="receiverScale"/> and the operands' larger precision,
    /// the one rule of every native lane: exact on the wide form while the dividend's alignment fits it
    /// (<see cref="CobolWide.DivTruncated"/>), else exact on the arbitrary-precision form (<see cref="CobolBig.DivTruncated"/>), never
    /// the quotient of the operands' 34-digit images. It carries that precision, not the working scale. A zero divisor raises
    /// <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).</summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="receiverScale">The number of fraction digits of the item the whole expression goes to.</param>
    [GeneratedCodeCallable]
    public static CobolExact DivTruncated(CobolExact a, CobolExact b, int receiverScale)
    {
        if (IsBinary64Operation(a, b)) return OfBinary64Operation(CobolFloat.Divide(a, b, SizeChecks.None), a.IsInfinite || b.IsInfinite, FloatKinds.OfOperation(a.Kind, b.Kind));
        int precision = Math.Max(a._precision, b._precision);
        return TruncatedQuotient(a, b, CobolNum.NestedQuotientScale(receiverScale, precision), precision);
    }

    /// <summary>The subsidiary quotient of a native <c>DIVIDE ... GIVING ... REMAINDER</c> over exact operands (ISO §2023:14.9.12.4 GR6c;
    /// DOC-A.1-70, DOC-A.1-123): the exact quotient truncated toward zero at <paramref name="scale"/>,
    /// identifier-3's decimal point location, with every integer digit, "derived from the quotient by truncation of digits at the least
    /// significant end". It is formed from the operands' exact values, not from the final transfer's 34-digit quotient
    /// (<see cref="DivToOdd"/>): a quotient past 34 digits (a size error at identifier-3, the remainder still stored with checking off,
    /// following GnuCOBOL 3.2's <c>cob_div_quotient</c> / <c>cob_div_remainder</c>) would lose its low-order digits there, so
    /// <c>dividend − subsidiary × divisor</c> would not be the remainder. The truncation is the nested quotient's
    /// (<see cref="DivTruncated"/>), at the receiver's own scale and not the working scale derived from it, and the precision is that
    /// scale. A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).
    /// <para>A float item's content among the operands makes the quotient a binary64 (docs/conformance DOC-A.1-92b): a
    /// nested selection that returned a float item's content (<c>DIVIDE M BY FUNCTION MAX (F M2) GIVING Q REMAINDER R</c>) is evaluated
    /// as <c>DIVIDE M BY F</c> is, the quotient <see cref="QuotientAtScale"/> stores being the binary64 one; the subsidiary quotient is
    /// that binary64 quotient, as the quotient is stored, truncated at <paramref name="scale"/>, not the exact operands' quotient, whose
    /// truncation can lie one unit below it (4.99999 for the binary64 quotient 5) and leave the remainder the difference.</para></summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="scale">The number of fraction digits of identifier-3.</param>
    [GeneratedCodeCallable]
    public static CobolExact SubsidiaryQuotient(CobolExact a, CobolExact b, int scale) =>
        !IsBinary64Operation(a, b) ? TruncatedQuotient(a, b, scale, scale)
            : FromBinary64(CobolFloat.Divide(a, b, SizeChecks.None), FloatKinds.OfOperation(a.Kind, b.Kind)) is var quotient && quotient.IsNonFinite(out _) ? quotient   // no digits to truncate
            : TruncatedQuotient(quotient.DecimalValue, From(1, 0), scale, scale);

    /// <summary>A float item's content as the plain exact value a fixed-point receiver takes from it
    /// (<see cref="CobolFloat.ConvertsExactly"/>); any other value is itself.</summary>
    internal CobolExact DecimalValue =>
        !_isFloatContent || IsNonFinite(out _) ? this
        : CobolFloat.ConvertsExactly(_binary64, _kind) ? Expansion(_binary64) : FromDec(CobolFloat.ShortestDecimal(_binary64, _kind));

    /// <summary>The quotient truncated toward zero at <paramref name="w"/> fraction digits, carrying <paramref name="precision"/>: exact
    /// on the wide form while the dividend's alignment fits it (<see cref="CobolWide.DivTruncated"/>), else exact on the
    /// arbitrary-precision form. The one truncated quotient of the nested quotient and the subsidiary quotient.</summary>
    private static CobolExact TruncatedQuotient(CobolExact a, CobolExact b, int w, int precision)
    {
        if (b.Sign == 0) throw CobolSizeError.ZeroDivide();
        if (a.TryAt(a.Scale, out CobolWide num) && b.TryAt(b.Scale, out CobolWide den))
        {
            int up = b.Scale + w - a.Scale;   // the dividend's alignment (CobolWide.DivTruncated), which must stay on the form
            if (up <= 0 || CobolWide.TryUp(num, up, out _))
                return new(CobolWide.DivTruncated(num, a.Scale, den, b.Scale, w), w, precision);
        }
        return Of(CobolBig.DivTruncated(a.AsBig(), b.AsBig(), w), precision);
    }

    /// <summary>The final-transfer native quotient of exact operands (DOC-A.1-123): the exact quotient of the two
    /// values reduced to the SDIDI's 34 digits once, by round-to-odd (<see cref="CobolDec.DivToOdd"/>'s rule), so the receiver's one
    /// rounding equals rounding the exact quotient. Every operand is an exact value, so both are divided as the integers they are at
    /// their own scales, whatever the divisor's digits (<see cref="Quotient"/>): the operands' images are never divided. A dividend that
    /// entered the SDIDI as its 34-digit image would make <c>A * A * A / (A * A)</c> of a 15-digit A store 999999999999998.
    /// <para><paramref name="intermediate"/> is the program's INTERMEDIATE ROUNDING mode where the statement reaches this quotient through
    /// the SDIDI lane (a floating-point literal beside the exact operand, docs/conformance DOC-A.1-82): PROHIBITED screens the quotient
    /// as every SDIDI intermediate is, and a quotient not exact in 34 digits raises EC-SIZE-TRUNCATION (ISO §2023:11.9.11.2 GR3d); any other
    /// mode leaves the round-to-odd value, which no later rounding sees as other than the exact quotient. The plain native lane passes
    /// <see cref="CobolRounding.Truncation"/>: it has no SDIDI intermediate to screen. A final transfer into a fixed-point
    /// resultant that has no such intermediate lands from <see cref="QuotientAtScale"/> instead.</para>
    /// A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).
    /// <para><paramref name="floatSignificandDigits"/> is a floating-point edited receiver's significand (§2023:13.18.40.3 SR15; 0 for any
    /// other): a significand of 33 to 36 digits is not at least two digits coarser than the 34, so the reduction keeps that many digits
    /// plus two (<see cref="CobolBig.QuotientToOdd"/>), as <see cref="CobolDec.DivFinal"/> does for SDIDI operands.</para></summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="intermediate">The INTERMEDIATE ROUNDING in effect.</param>
    /// <param name="floatSignificandDigits">The number of significant digits of a floating-point receiver, or 0 for any
    /// other receiver.</param>
    [GeneratedCodeCallable]
    public static CobolDec DivToOdd(CobolExact a, CobolExact b, CobolRounding intermediate, int floatSignificandDigits = 0)
    {
        if (IsBinary64Operation(a, b)) return OfBinary64Operation(CobolFloat.Divide(a, b, SizeChecks.None), a.IsInfinite || b.IsInfinite, FloatKinds.OfOperation(a.Kind, b.Kind)).Image;
        if (intermediate == CobolRounding.Prohibited || floatSignificandDigits <= 32)
            return Quotient(a, b, intermediate, jam: intermediate != CobolRounding.Prohibited);
        CobolBig dividend = a.AsBig(), divisor = b.AsBig();
        return CobolBig.QuotientToOdd(dividend.Value, -dividend.Scale, divisor.Value, -divisor.Scale, floatSignificandDigits + 2);
    }

    /// <summary>The exact quotient of two exact values reduced to the SDIDI's 34 digits once: round-to-odd with <paramref name="jam"/>, else
    /// in <paramref name="mode"/> (MEAN's, MEDIAN's and MIDRANGE's single division of an exact sum). On the wide form while both operands
    /// are on it (<see cref="CobolWide.QuotientDec(int, CobolWide, int, CobolRounding, bool)"/>), else on the arbitrary-precision form.</summary>
    internal static CobolDec Quotient(CobolExact a, CobolExact b, CobolRounding mode, bool jam)
    {
        if (b.Sign == 0) throw CobolSizeError.ZeroDivide();
        return !a._isBig && !b._isBig
            ? a.Significand.QuotientDec(a.Scale, b.Significand, b.Scale, mode, jam)
            : CobolBig.QuotientDec(a.AsBig(), b.AsBig(), mode, jam);
    }

    /// <summary>The final transfer of a native quotient into a fixed-point resultant, landed from the exact quotient:
    /// <c>a / b</c> rounded once at <paramref name="toScale"/> in the receiver's <paramref name="mode"/> from the true remainder
    /// (PROHIBITED raises on an inexact quotient, §2023:14.7.4.3 GR7) and landed as <see cref="ToUnscaled"/> lands a value. A quotient the
    /// receiver cannot hold keeps the exact quotient's own low-order digits (GnuCOBOL's <c>cob_decimal_div</c> then
    /// <c>cob_decimal_get_field</c>) and not the low-order digits of the 34-digit round-to-odd image (which can differ,
    /// 000003000100000000 for 000003000000000000). A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).</summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="toScale">The number of fraction digits of the resultant item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="checkedTransfer">Whether a quotient too large for the result is a size error; otherwise its low-order
    /// digits are kept.</param>
    [GeneratedCodeCallable]
    public static Int128 QuotientAtScale(CobolExact a, CobolExact b, int toScale, CobolRounding mode, bool checkedTransfer)
    {
        if (IsBinary64Operation(a, b))
        {
            double quotient = CobolFloat.Divide(a, b, SizeChecks.None);
            FloatKind kind = FloatKinds.OfOperation(a.Kind, b.Kind);
            return checkedTransfer ? CobolFloat.ToScaled(quotient, kind, toScale, mode) : CobolFloat.ToScaledUnchecked(quotient, kind, toScale, mode);
        }
        if (b.Sign == 0) throw CobolSizeError.ZeroDivide();
        return TryQuotientAtScale(a, b, toScale, mode, checkedTransfer, out Int128 landed)
            ? landed
            : CobolBig.QuotientAtScale(a.AsBig(), b.AsBig(), toScale, mode, checkedTransfer);
    }

    /// <summary><see cref="QuotientAtScale"/> into the unsigned 16-byte binary container (<see cref="ToUnscaledMagnitude"/>).</summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="toScale">The number of fraction digits of the receiving item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="checkedTransfer">Whether a quotient too large for the result is a size error; otherwise its low-order digits are kept.</param>
    [GeneratedCodeCallable]
    public static UInt128 QuotientMagnitudeAtScale(CobolExact a, CobolExact b, int toScale, CobolRounding mode, bool checkedTransfer) =>
        IsBinary64Operation(a, b)
            ? FromBinary64(CobolFloat.Divide(a, b, SizeChecks.None), FloatKinds.OfOperation(a.Kind, b.Kind)).ToUnscaledMagnitude(toScale, mode, checkedTransfer)
            : CobolBig.QuotientMagnitudeAtScale(a.AsBig(), b.AsBig(), toScale, mode, checkedTransfer);

    /// <summary><see cref="QuotientAtScale"/> into a native binary container (<see cref="ToUnscaledBits"/>).</summary>
    /// <param name="a">The dividend.</param>
    /// <param name="b">The divisor.</param>
    /// <param name="toScale">The number of fraction digits of the receiving item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="bits">The number of bits of the receiving item.</param>
    [GeneratedCodeCallable]
    public static Int128 QuotientBitsAtScale(CobolExact a, CobolExact b, int toScale, CobolRounding mode, int bits)
    {
        if (TryBinary64Operands(a, b, out double x, out double y)) return CobolFloat.ToScaledBits(CobolFloat.Div(x, y), FloatKinds.OfOperation(a.Kind, b.Kind), toScale, mode, bits);
        if (b.Sign == 0) throw CobolSizeError.ZeroDivide();
        return CobolBig.QuotientBitsAtScale(a.AsBig(), b.AsBig(), toScale, mode, bits);
    }

    /// <summary>The final-transfer quotient on the 256-bit form: both operands on it, the dividend's alignment to the receiver's scale
    /// on it, and the truncated quotient and the divisor within 128 bits (so the remainder is, and <see cref="RoundingRule"/>
    /// rounds it once). Anything wider is the third form's, which is exact at any size.</summary>
    private static bool TryQuotientAtScale(CobolExact a, CobolExact b, int toScale, CobolRounding mode, bool checkedTransfer, out Int128 landed)
    {
        landed = 0;
        if (!a.TryAt(a.Scale, out CobolWide numerator) || !b.TryAt(b.Scale, out CobolWide divisor)) return false;
        long up = (long)b.Scale + toScale - a.Scale;
        if (up > 0 ? up > 76 || !CobolWide.TryUp(numerator, (int)up, out numerator)
            : up < 0 && (up < -76 || !CobolWide.TryUp(divisor, (int)-up, out divisor))) return false;
        CobolWide quotient = CobolWide.DivRem(numerator, divisor, out CobolWide remainder);
        var (_, quotientHigh, quotientLow) = quotient.Parts;
        bool negative = numerator.Sign != 0 && (numerator.Sign < 0) != (divisor.Sign < 0);
        var (_, divisorHigh, divisorLow) = divisor.Parts;
        var (_, _, remainderLow) = remainder.Parts;   // |remainder| < |divisor| < 2^128, so its high half is zero
        if (quotientHigh != 0 || divisorHigh != 0) return false;
        if (remainder.Sign != 0 && RoundingRule.Bumps(mode, negative, !UInt128.IsEvenInteger(quotientLow), remainderLow, divisorLow))
        {
            if (quotientLow == UInt128.MaxValue) return false;
            quotientLow++;
        }
        landed = Int128Landing.Land(negative, 0, quotientLow, mode, checkedTransfer, "the value");
        return true;
    }

    /// <summary>The value's integer at its own <see cref="Scale"/>: the wide form, or the SDIDI's significand.</summary>
    private CobolWide Significand => _sdidi ? CobolWide.From(_dec.Sig) : _wide;

    /// <summary>The negation, on the value's own carrier; the same precision. An approximation negates as the BINARY64 it remembers:
    /// the sign flip of a binary64 is exact, so <c>- FUNCTION MAX (F FUNCTION EXP10 (-3))</c> lands the negated double,
    /// not the truncation of the negated decimal one binary64 below it; a float item's content stays the content of the negated binary64
    /// (<see cref="TryBinary64"/>). Every other operation forms a new value and drops the memory.</summary>
    /// <param name="a">The value.</param>
    [GeneratedCodeCallable]
    public static CobolExact Negate(CobolExact a)
    {
        CobolExact negated = a._isBig ? new(CobolBig.Negate(a._big), a._precision)
            : a._isApproximation ? new(CobolDec.Negate(a._dec), a._precision, -a._binary64)
            : a._sdidi ? new(CobolDec.Negate(a._dec), a._precision)
            : new(CobolWide.Negate(a._wide), a._scale, a._precision);
        return a._isFloatContent ? new(negated, -a._binary64, a._kind) : negated;
    }

    /// <summary>The native power to an integer exponent: the exact power, GnuCOBOL's
    /// <c>cob_decimal_pow</c> (<c>mpz_pow_ui</c> with scale × n), for a positive exponent, on the wide form while it
    /// fits (<see cref="CobolWide.TryPow"/>), else on the arbitrary-precision form (<see cref="CobolBig.Pow"/>, which keeps the first
    /// <see cref="CobolBig.HeldDigits"/> digits of a power too long to be written out), and reduced to the
    /// SDIDI's 34 digits once, by round-to-odd, wherever a consumer lowers it (<see cref="Image"/>): <c>1.01 ** 119</c> into
    /// <c>PIC 9V9(30)</c> is …851 as GnuCOBOL and the exact value give, where a chain of round-to-odd products would drift to
    /// …852. A zero exponent is 1 and a negative one is §2023:8.8.1.5.4 GR3's reciprocal <c>1 / (b ** |e|)</c>, one rounding of the exact
    /// quotient, whose range is the reciprocal's own: <c>2 ** -999999999</c> is a value near zero. The §2023:8.8.1.2 rule-6 screen is
    /// <see cref="CobolPower.ScreenRule6(double, double)"/>, written once. The precision is the base's
    /// times a non-negative exponent (the multiple), and the reciprocal's own fraction digits.</summary>
    /// <param name="b">The base.</param>
    /// <param name="e">The exponent, an integer of either sign.</param>
    [GeneratedCodeCallable]
    public static CobolExact Pow(CobolExact b, Int128 e) => PowInteger(b, CobolBig.From(CobolWide.From(e), 0));

    private static CobolExact PowInteger(CobolExact b, CobolBig e)
    {
        double exponent = e.IntegerToDouble();
        CobolPower.ScreenRule6(b.Sign, exponent);
        if (e.Sign == 0) return From(1, 0);
        if (b._isFloatContent) return OfBinary64Operation(CobolPower.Binary64(b._binary64, exponent), b.IsInfinite, FloatKinds.OfOperation(b.Kind, FloatKind.Approximation));
        CobolBig n = e.Sign < 0 ? CobolBig.Negate(e) : e;
        if (TryWidePower(b, Math.Abs(exponent), out CobolExact power))
        {
            if (e.Sign > 0) return power;
            CobolDec reciprocal = Quotient(From(1, 0), power, CobolRounding.Truncation, jam: true);
            return new(reciprocal, CobolDec.FractionDigits(reciprocal));
        }
        if (e.Sign > 0) return Of(CobolBig.Pow(b.AsBig(), n), Places(b._precision * Math.Abs(exponent)));
        // The reciprocal's 34 digits: an SDIDI value where that has their exponent, else a value nearer to zero on this lane's own form.
        CobolBig held = CobolBig.ReciprocalPower(b.AsBig(), n, digits: 34);
        return held.TryToDec(out CobolDec dec) ? new(dec, CobolDec.FractionDigits(dec)) : Of(held, Places(held.Scale));
    }

    /// <summary>The largest scale of a power held on the wide form: with the 77 digits the form has, the power and its reciprocal both lie inside
    /// the SDIDI's exponents, so the reciprocal is that carrier's quotient.</summary>
    private const int WidePowerScale = 6_000;

    /// <summary>The power on the wide form, where that holds it.</summary>
    private static bool TryWidePower(CobolExact b, double n, out CobolExact power)
    {
        power = default;
        if (!(n <= int.MaxValue) || Math.Abs(b.Scale * n) > WidePowerScale
            || !b.TryAt(b.Scale, out CobolWide wide) || !CobolWide.TryPow(wide, (long)n, out CobolWide unscaled)) return false;
        power = new(unscaled, (int)(b.Scale * n), Places(b._precision * n));
        return true;
    }

    /// <summary>The fraction digits a formed value is said to carry: a count no nested quotient above it needs in full once it passes the
    /// places such a quotient can keep.</summary>
    private static int Places(double places) => (int)Math.Clamp(places, -2 * CobolBig.LeastMagnitudeScale, 2 * CobolBig.LeastMagnitudeScale);

    /// <summary>The native power of an exact operand whose exponent the compiler did not prove an integer: the exact power
    /// (<see cref="Pow"/>) when the exponent is an integer and neither operand is a binary64, else the binary64
    /// approximation of §2023:8.8.1.3, in the kind of its operands. A float item's content owns the operation it takes part in
    /// (<see cref="TryBinary64Operands"/>), so <c>M ** FUNCTION MAX (F M2)</c> is <c>M ** F</c> when MAX selected F, a run-time fact the
    /// compiler cannot see: the result is then a float item's content (<see cref="FromBinary64"/>);
    /// otherwise an approximation (<see cref="FromApproximation"/>). The
    /// §2023:8.8.1.2 rule-6 screen is <see cref="CobolPower.Binary64(double, double)"/>'s, written once; <paramref name="taken"/> is the
    /// range conditions whose checking is enabled (<see cref="CobolPower.Binary64Checked(double, double, SizeChecks)"/>).
    /// <paramref name="negativeBaseRealRoots"/> is the COBOL-85 form of the negative-base rule (
    /// <c>DialectBehavior.NegativeBaseRequiresIntegerExponent</c>): the exponent's exact value decides whether a real result exists
    /// (<see cref="CobolPower.Binary64(CobolExact, CobolExact, SizeChecks, bool)"/>).</summary>
    /// <param name="b">The base.</param>
    /// <param name="e">The exponent.</param>
    /// <param name="taken">The size error conditions the statement checks for.</param>
    /// <param name="negativeBaseRealRoots">Whether a negative base is admitted wherever the power is a real number, the COBOL-85 rule.</param>
    [GeneratedCodeCallable]
    public static CobolExact PowReal(CobolExact b, CobolExact e, SizeChecks taken = SizeChecks.None, bool negativeBaseRealRoots = false)
    {
        // An exponent whose carrier the compiler could not prove an integer (FUNCTION FACTORIAL (N), N * NUMVAL ("1")) is one by value
        // here, and an integer exponent over an exact base is the exact power (§2023:8.8.1.3's implementor determination, DOC-A.1-123).
        if (!(b._isFloatContent || b._isApproximation || e._isFloatContent || e._isApproximation) && e.AsBig().TryInteger(out CobolBig n))
            return PowInteger(b, n);
        return OfBinary64Result(CobolPower.Binary64(b, e, taken, negativeBaseRealRoots), FloatKinds.OfOperation(b.Kind, e.Kind));
    }

    /// <summary>The binary64 nearest <c>b ** e</c> where both operands are exact values and the power is a rational number: an integer exponent, or an exponent
    /// p/q over a base that is the q-th power of a decimal number (<see cref="CobolBig.TryRoot"/>). The power is then that root's exact power,
    /// rounded once. The caller has screened rule 6 and knows the power to lie inside binary64's normal range.</summary>
    internal static bool TryRationalPower(CobolExact b, CobolExact e, out double power)
    {
        power = 0;
        if (b._isFloatContent || b._isApproximation || e._isFloatContent || e._isApproximation
            || !CobolBig.TryRoot(b.AsBig(), e.AsBig(), out CobolBig root, out CobolBig n)) return false;
        power = PowInteger(Of(root, root.Scale), n).AsBinary64();
        return true;
    }

    /// <summary>Is this value p/q in lowest terms with q odd, and is p odd: the one question §1985:VI.6.2.3 GR5c
    /// ("If no real number exists as the result of the evaluation, the size error condition exists") asks of an exponent over a negative
    /// base, answered on the exact value (<see cref="CobolBig.HasOddDenominator"/>). For an odd q the q-th root of a negative number is
    /// real and negative, so the power is the real number <c>±|b|^(p/q)</c>, negative exactly when p is odd; for an even q no real
    /// result exists. A float item's content is its exact binary expansion <c>m × 2^−k</c> (<see cref="FromBinary64"/>), so a
    /// non-integer one never has an odd denominator; an engine approximation is its shortest decimal (<see cref="FromApproximation"/>),
    /// the value an exact operation reads it as.</summary>
    internal bool HasOddDenominator(out bool oddNumerator) => AsBig().HasOddDenominator(out oddNumerator);

    /// <summary>This value with the fraction digits <paramref name="precision"/> (an integer function's value is held at 0).</summary>
    internal CobolExact WithPrecision(int precision)
    {
        CobolExact value = _isBig ? new(_big, precision) : _isApproximation ? new(_dec, precision, _binary64)
            : _sdidi ? new(_dec, precision) : new(_wide, _scale, precision);
        return _isFloatContent ? new(value, _binary64, _kind) : value;
    }

    /// <summary>The final transfer: this value moved to the receiver's <paramref name="toScale"/> and
    /// rounded once with the receiver's <paramref name="mode"/>, through <see cref="CobolWide.ToUnscaled"/> for the wide form (an SDIDI
    /// value as its significand at its own exponent) and <see cref="CobolBig.ToUnscaled"/> for the arbitrary-precision one, so a
    /// checked transfer past the carrier is EC-SIZE-TRUNCATION and PROHIBITED raises on an inexact one, and an unchecked one keeps the
    /// value's own low-order digits a store can use, exactly as the wide value's: <c>COMPUTE R = P*P / 7</c> stores 571571143 as
    /// GnuCOBOL does. A float item's content is landed as the item is (<see cref="CobolFloat.ToScaled"/>).</summary>
    /// <param name="toScale">The number of fraction digits of the receiving item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="checkedTransfer">Whether a value too large for the result is a size error; otherwise its low-order digits are kept.</param>
    [GeneratedCodeCallable]
    public Int128 ToUnscaled(int toScale, CobolRounding mode, bool checkedTransfer) =>
        _isFloatContent ? (checkedTransfer
            ? CobolFloat.ToScaled(_binary64, _kind, toScale, mode) : CobolFloat.ToScaledUnchecked(_binary64, _kind, toScale, mode))
        : _isBig ? _big.ToUnscaled(toScale, mode, checkedTransfer)
        : _sdidi ? CobolWide.From(_dec.Sig).ToUnscaled(-_dec.Exp, toScale, mode, checkedTransfer)
        : _wide.ToUnscaled(_scale, toScale, mode, checkedTransfer);

    /// <summary>The final transfer into the unsigned 16-byte binary container, whose values reach 2^128 - 1 (DOC-A.1-208), past
    /// <see cref="Int128.MaxValue"/>, the ceiling of <see cref="ToUnscaled"/>: the value's magnitude in <c>[0, 2^128)</c>, rounded once in
    /// the receiver's <paramref name="mode"/>. It is the exact lane's twin of <c>CobolDec.ToUnscaledMagnitude</c>; a magnitude of 2^128 or
    /// more has the disposition of <see cref="ToUnscaled"/>.</summary>
    /// <param name="toScale">The number of fraction digits of the receiving item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="checkedTransfer">Whether a value too large for the result is a size error; otherwise its low-order digits are kept.</param>
    [GeneratedCodeCallable]
    public UInt128 ToUnscaledMagnitude(int toScale, CobolRounding mode, bool checkedTransfer) =>
        IsNonFinite(out _) ? (UInt128)Int128.Abs(ToUnscaled(toScale, mode, checkedTransfer)) : DecimalValue.AsBig().ToUnscaledMagnitude(toScale, mode, checkedTransfer);

    /// <summary>The unchecked transfer into a native binary container of <paramref name="bits"/> bits (COMP-5, BINARY-CHAR and its family), which keeps the
    /// low-order bits of a value past it (DOC-A.1-70): the value rounded once in the receiver's <paramref name="mode"/>, its magnitude reduced modulo
    /// 2^<paramref name="bits"/> with the sign kept, which the store's own wrap turns into the container's content. The low-order 38 digits that
    /// <see cref="ToUnscaled"/> keeps past the carrier do not determine them: 10^38 is a multiple of 2^38 and of no higher power of 2.</summary>
    /// <param name="toScale">The number of fraction digits of the receiving item.</param>
    /// <param name="mode">The rounding of the digits after them.</param>
    /// <param name="bits">The number of bits of the receiving item.</param>
    [GeneratedCodeCallable]
    public Int128 ToUnscaledBits(int toScale, CobolRounding mode, int bits) =>
        _isFloatContent ? CobolFloat.ToScaledBits(_binary64, _kind, toScale, mode, bits)
        : !_isBig && !_sdidi && _scale == toScale && _wide.TryToInt128(out Int128 whole) ? whole
        : AsBig().ToUnscaledBits(toScale, mode, bits);

    /// <summary>The value on the wide form at a scale of at least 0 (an integer the product of a positive exponent left at a
    /// negative scale written out there), or false for an SDIDI value, an arbitrary-precision one, or one that leaves the form when
    /// written out: the one question the consumers that keep every digit (<c>FunctionValueField.OfExact</c>,
    /// <c>NumericArguments.IntegerArgExact</c>) ask before they take their wide arm, or their SDIDI arm over <see cref="Image"/>.</summary>
    internal bool TryWide(out CobolWide wide, out int scale)
    {
        (wide, scale) = (_wide, Math.Max(0, _scale));
        return !_sdidi && !_isBig && (_scale >= 0 || CobolWide.TryUp(_wide, -_scale, out wide));
    }

    /// <summary>The unscaled value at <paramref name="scale"/> (at least <see cref="Scale"/>) on the wide form, only zeros appended;
    /// false when it is past the 256-bit range (an arbitrary-precision value always is) or holds a digit finer than
    /// <paramref name="scale"/>.
    /// <para>An SDIDI value aligns from its own exponent, the <see cref="Scale"/> the common scale is the largest of: its significand
    /// times <c>10^(scale + Exp)</c>. A negative common scale is legitimate (every argument an SDIDI with a positive exponent:
    /// <c>SUM (1.0E40, 1.0E5, -1.0E40)</c> aligns at scale −4 as the integers 10^36, 10 and −10^36). <see cref="CobolWide.TryFrom"/>
    /// is not this alignment: it writes a positive exponent out at scale 0, so a guard against its scale would refuse every such list and
    /// send the body to the 34-digit images.</para></summary>
    internal bool TryAt(int scale, out CobolWide aligned)
    {
        aligned = default;
        int own = Scale;
        return !_isBig && !IsNaN && scale >= own && CobolWide.TryUp(Significand, scale - own, out aligned);
    }

    /// <summary>Every value of <paramref name="xs"/> on the wide form at their common scale (the largest of their scales, at which
    /// each is exact), or false, and the caller forms the work on the arbitrary-precision form (<see cref="Add"/>) or, for the bodies
    /// that have no such form yet, on the SDIDI images.</summary>
    internal static bool TryAlign(ReadOnlySpan<CobolExact> xs, out CobolWide[] aligned, out int scale)
    {
        scale = int.MinValue;
        foreach (CobolExact x in xs) scale = Math.Max(scale, x.Scale);
        aligned = new CobolWide[xs.Length];
        for (int i = 0; i < xs.Length; i++)
            if (!xs[i].TryAt(scale, out aligned[i])) return false;
        return true;
    }

    /// <summary>Where a value that has no digits stands among those that have: a NaN below every value (<see cref="CobolDec.Compare(CobolDec, CobolDec)"/>'s
    /// rule), then negative infinity, every finite value (0), and positive infinity.</summary>
    private int BeyondFinite => !IsNaN ? 0 : !IsInfinite ? -2 : _binary64 < 0 ? -1 : 1;

    /// <summary>The order of a binary64 and an exact value under native arithmetic (§2023:8.8.4.2.4), as the binary64 -1, 0 or +1 that a relation
    /// compares with zero, or a NaN for a NaN, of which every relation but NOT = is false. The exact value takes part as its nearest binary64, as
    /// it does in a binary64 operation, except beside an infinity: that is farther from zero than every finite value, and a finite value past the
    /// range of binary64, 10 ** 400, has the infinity for its nearest binary64.</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrderBinary64(double a, CobolExact b)
    {
        if (double.IsInfinity(a) && !b.IsNonFinite(out _)) return a > 0 ? 1 : -1;
        double y = b.ToDouble();
        return a < y ? -1 : a > y ? 1 : a == y ? 0 : double.NaN;
    }

    /// <summary><see cref="OrderBinary64"/> of a relation whose left operand is the exact value.</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrderWithBinary64(CobolExact a, double b) => -OrderBinary64(b, a);

    /// <summary>The algebraic comparison of two exact values (−1/0/+1; ISO §2023:8.8.4.2.4: "a comparison is made with respect to the
    /// algebraic value of the operands"), never of an image, and exact for every pair: two SDIDI values by their own compare, two wide
    /// values on the wide form at their own scales (<see cref="CobolWide.Compare"/>, which never aligns past the range), a mixed
    /// pair with the SDIDI value written on the wide form at its own exponent, or, when its integer is past the 256-bit range, on the
    /// arbitrary-precision form (a wide value at a negative scale can be larger still), and any pair with an arbitrary-precision value on that
    /// form (<see cref="CobolBig.Compare"/>). The ordering every selection over mixed carriers
    /// takes (<c>SelectionFunctions.OrdMaxExact</c> and its siblings, and <see cref="FunctionValueField"/>'s temporaries).</summary>
    /// <param name="a">The first operand.</param>
    /// <param name="b">The second operand.</param>
    [GeneratedCodeCallable]
    public static int Compare(CobolExact a, CobolExact b)
    {
        int beyondA = a.BeyondFinite, beyondB = b.BeyondFinite;
        if (beyondA != 0 || beyondB != 0) return beyondA.CompareTo(beyondB);
        if (a._isBig || b._isBig) return CobolBig.Compare(a.AsBig(), b.AsBig());
        if (a._sdidi && b._sdidi) return CobolDec.Compare(a._dec, b._dec);
        if (!a._sdidi && !b._sdidi) return CobolWide.Compare(a._wide, a._scale, b._wide, b._scale);
        // A mixed pair: the SDIDI value written on the wide form at its own exponent. When that leaves the 256-bit range the pair
        // is not ordered by its sign (a wide value at a negative scale, PIC 9(20)P(10) cubed, can be larger still): it goes to the
        // arbitrary-precision form.
        bool aWide = !a._sdidi;
        CobolExact dec = aWide ? b : a, wide = aWide ? a : b;
        if (!CobolWide.TryFrom(dec._dec, out CobolWide w, out int s)) return CobolBig.Compare(a.AsBig(), b.AsBig());
        int order = CobolWide.Compare(wide._wide, wide._scale, w, s);
        return aWide ? order : -order;
    }

    /// <summary>The unsigned binary value of a bit configuration, most-significant position first ('0' and '1' only): on the 256-bit
    /// form up to its 256 positions, else on the arbitrary-precision form.</summary>
    internal static CobolExact OfBits(string bits)
    {
        if (bits.Length > 256) return Of(CobolBig.FromBits(bits), 0);
        UInt128 hi = 0, lo = 0;
        foreach (char c in bits)
        {
            hi = (hi << 1) | (lo >> 127);
            lo = (lo << 1) | (uint)(c - '0');
        }
        return new(CobolWide.FromParts(false, hi, lo), 0, 0);
    }

    /// <summary>The magnitude of an integer value as little-endian bytes (<see cref="CobolBig.IntegerMagnitudeBytes"/>).</summary>
    internal byte[] IntegerMagnitudeBytes() => AsBig().IntegerMagnitudeBytes();

    /// <summary>A computed value (a sum, a difference, a remainder) rounded once to the SDIDI's 34 digits in <paramref name="mode"/>, where
    /// <see cref="Image"/>'s round-to-odd is the lowering of an operand that something else rounds next: an SDIDI as itself.</summary>
    internal CobolDec ToDecRounded(CobolRounding mode) =>
        _isBig ? _big.ToDec(mode, jam: false) : _sdidi ? _dec : _wide.ToDecRounded(_scale, mode);

    /// <summary>The truncated remainder (<c>REM</c>) or the floored modulus (<c>MOD</c>) of two exact values past the wide form, exact
    /// (<see cref="CobolBig.Remainder"/>) at their larger scale; the caller owns the zero-divisor rule. Over an infinity or a NaN it is the
    /// binary64 remainder the item holding it has (<see cref="NumericFunctions.RemReal"/>); a MOD never meets one, because its arguments are
    /// integers (<see cref="NumericArguments.IntegerArgExact"/>).</summary>
    internal static CobolExact Remainder(CobolExact a, CobolExact b, bool floored) =>
        a.IsNonFinite(out _) || b.IsNonFinite(out _)
            ? FromBinary64(NumericFunctions.RemReal(a.AsBinary64(), b.AsBinary64()))
            : Of(CobolBig.Remainder(a.AsBig(), b.AsBig(), floored), 0);

    /// <summary>The integer part of an arbitrary-precision value (truncation toward zero, or the floor) held at precision 0, and whether
    /// a fraction was dropped (§2023:15.3 type 6's integrality test).</summary>
    internal CobolExact IntegerPartBig(bool floor, out bool hadFraction) =>
        Of(AsBig().IntegerPart(floor, out hadFraction), 0);

    /// <summary>FRACTION-PART of an arbitrary-precision value: <c>argument − INTEGER-PART (argument)</c>, at its own scale.</summary>
    internal CobolExact FractionPartBig() => Of(AsBig().FractionPart(), _precision);

    /// <summary>The digits of the unscaled magnitude, whichever form holds the value (no sign, no scale): what a temporary that shows every
    /// digit of an exact value writes out (<c>DeviceNumber.ReturnedValueProfile</c>). Text, so the raw arbitrary-precision type
    /// stays inside <see cref="CobolBig"/>.</summary>
    internal string MagnitudeDigits() =>
        _isBig ? _big.MagnitudeDigits() : _sdidi ? DecUnscaled.UAbs(_dec.Sig).ToString(System.Globalization.CultureInfo.InvariantCulture) : _wide.MagnitudeDigits();

    /// <summary>Is this an SDIDI (<see cref="Image"/> is the value itself)?</summary>
    internal bool IsDec => _sdidi;

    /// <summary>Is this the arbitrary-precision form? The consumers with a wide arm and an SDIDI arm ask before they choose.</summary>
    internal bool IsBig => _isBig;
}
