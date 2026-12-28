// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The returned value of a numeric or integer function, as a data item that DISPLAY shows (ISO/IEC 1989:2023 §2023:15.4,
/// "The evaluation of a function produces a returned value in a temporary elementary data item"; §2023:15.4.1, "When
/// native arithmetic is in effect, the characteristics and representation of the returned value are defined by the
/// implementor"; §2023:14.9.11.4 GR1, "Any conversion of data required between literal-1 or the data item referenced by
/// identifier-1 and the device is defined by the implementor"; docs/conformance DOC-A.1-92).
/// <para>What the field is. A function's temporary has a description - digit positions, fraction digits, a sign - and
/// DISPLAY shows it exactly as it shows any other numeric item of that description
/// (<see cref="DeviceNumber.DisplayDecimal(Int128, in NumProfile, bool)"/>): the decimal point at the scale, a signed
/// item's leading <c>+</c> or <c>-</c>. Because the standard leaves the description to the implementor, Wise Owl COBOL's
/// determination is the description GnuCOBOL 3.2.0 gives each function's temporary, and it is one of three shapes:</para>
/// <list type="bullet">
///   <item><b>The argument's own description</b> (<see cref="OfItem"/>, <see cref="OfLiteral"/>): ABS, MAX, MIN, an odd
///         count's MEDIAN and a single argument's MEAN return the content of an argument (§2023:15.7.1 for ABS, §2023:15.59.4 RV1)
///         and §2023:15.63.4 RV1 for the selections), so the temporary is a copy of that argument's item: <c>FUNCTION MAX(U S)</c>
///         shows the greater item exactly as <c>DISPLAY</c> of that item does, and ABS keeps the argument's description with
///         the sign made positive.</item>
///   <item><b>The description of the value</b> (<see cref="OfValue"/>): every other exact function, and an arithmetic
///         expression used as an argument, returns a value whose description is derived from the value alone -
///         <see cref="DeviceNumber.DeviceFunctionText(CobolDec, bool)"/> owns the rule. A value of more than 38 digits on the exact
///         wide intermediate keeps every digit under the same rule (<see cref="OfWide"/>).</item>
///   <item><b>The binary64 image</b> (<see cref="OfFloat"/>): a floating-point value keeps the shortest round-trip image a
///         floating-point item has (GnuCOBOL's 100-digit float image is not copied).</item>
/// </list>
/// <para>The same item is what <c>FUNCTION LENGTH</c> and <c>FUNCTION BYTE-LENGTH</c> measure (<see cref="Length"/>, <see cref="ByteLength"/>):
/// a function-identifier "references the unique data item that results from the evaluation of a function" (§2023:8.4.3.2.1), so both
/// functions measure the temporary by the description above and never a fixed width of the implementation's own. They measure it in
/// different units: BYTE-LENGTH in bytes (§2023:15.14.4 RV1), LENGTH in national character positions for a usage-national item (§2023:15.50.4 RV2)
/// and in alphanumeric character positions otherwise (r3). The two differ only for the copy of a USAGE NATIONAL argument.</para>
/// <para>One struct carries all three so that a function nested in another function's argument list (<c>ABS(INTEGER(X))</c>,
/// <c>MAX(ABS(X) 3)</c>) hands its caller its description and not only its value - the selection picks a description
/// as well as a value. The compiler builds it only for the functions that select or copy
/// (<c>FunctionDeviceText</c>); every other function's text is <see cref="DeviceNumber.DeviceFunctionText(CobolDec, bool)"/> of its value.</para>
/// </summary>
[GeneratedCodeCallable]
public readonly struct FunctionValueField
{
    /// <summary>What the temporary is: a value the value describes, a copy of an item, a binary64 image, or a value of more than
    /// 38 digits held exactly, on the wide intermediate or past it (<see cref="OfWide"/>, <see cref="OfExact"/>), described by its
    /// digits or by the item it was copied from (<see cref="OfWideItem"/>).</summary>
    private enum Shape : byte { Value, Item, Float, Exact, ExactItem }

    /// <summary>The temporary's SDIDI value. For a temporary that <see cref="HoldsExact"/> it is only the round-to-odd image of
    /// <see cref="_exact"/>, and <see cref="Compare"/> never orders by that image: a pair holding an exact value is ordered by the
    /// exact values.</summary>
    private readonly CobolDec _value;
    private readonly NumProfile _item;
    private readonly string? _image;
    private readonly Shape _shape;
    private readonly int _positions;
    private readonly int _bytes;
    private readonly CobolExact _exact;

    private FunctionValueField(Shape shape, CobolDec value, in NumProfile item, int positions, int bytes, string? image = null)
    {
        _shape = shape;
        _value = value;
        _item = item;
        _positions = positions;
        _bytes = bytes;
        _image = image;
    }

    /// <summary>A temporary holding a value of more than 38 digits exactly (<paramref name="exact"/>, on the wide form or past it).</summary>
    private FunctionValueField(CobolExact exact, in NumProfile item, int bytes)
        : this(Shape.Exact, exact, item, bytes, bytes) { }

    /// <summary>A temporary holding its value exactly, <paramref name="shape"/> saying what describes it.</summary>
    private FunctionValueField(Shape shape, CobolExact exact, in NumProfile item, int positions, int bytes)
        : this(shape, exact.Image, item, positions, bytes) => _exact = exact;

    /// <summary>Is <see cref="_exact"/> the value, and <see cref="_value"/> its image?</summary>
    private bool HoldsExact => _shape is Shape.Exact or Shape.ExactItem;

    /// <summary>The temporary whose positions are its bytes: every temporary but the copy of a USAGE NATIONAL item, whose position is two bytes.</summary>
    private FunctionValueField(Shape shape, CobolDec value, in NumProfile item, int bytes, string? image = null)
        : this(shape, value, item, bytes, bytes, image) { }

    /// <summary>The temporary's LENGTH in bytes - what <c>FUNCTION BYTE-LENGTH</c> of the function call answers (ISO/IEC 1989:2023
    /// §2023:15.14.4 RV1 - "the length of argument-1 in number of bytes"; §2023:8.4.3.2.4 GR1 - "A function-identifier references a temporary data
    /// item"; docs/conformance DOC-A.1-92). <c>FUNCTION LENGTH</c> reads <see cref="Length"/>, which is the same
    /// number for every temporary but the copy of a USAGE NATIONAL argument. It is the same item DISPLAY shows (<see cref="DeviceText"/>), so the two cannot
    /// disagree: a copy of an argument is the bytes of that argument's item (a packed argument's, a binary one's), an item the value
    /// describes is the 4-byte or 8-byte binary item or the DISPLAY item of its digits (<see cref="DeviceNumber.ReturnedValueProfile(CobolDec, out string, out int)"/>), and a
    /// binary64 result is the 8-byte floating-point item (the 100-digit image GnuCOBOL gives it is not copied).</summary>
    [GeneratedCodeCallable]
    public long ByteLength => _bytes;

    /// <summary>The temporary's LENGTH in positions - what <c>FUNCTION LENGTH</c> of the function call answers (ISO/IEC 1989:2023 §2023:15.50.4 RV2 - a
    /// usage-national item is measured in national character positions; r3 - any other item that is neither national nor boolean in alphanumeric
    /// character positions). It differs from <see cref="ByteLength"/> for exactly one temporary, the copy of a USAGE NATIONAL
    /// argument (a position is two bytes); the two are stated by the compiler from the argument item's own facts (<see cref="OfItem"/>).</summary>
    [GeneratedCodeCallable]
    public long Length => _positions;

    /// <summary>The temporary is a copy of the data item <paramref name="item"/> (an argument that is a field). <paramref name="positions"/> and
    /// <paramref name="bytes"/> are the item's own length by §2023:15.50.4 and §2023:15.14.4 - the compiler's one reading of the item
    /// (<c>ItemLength.Positions</c>, <c>DataItem.ByteWidth</c>), never re-derived from the profile, which does not say a national item's
    /// position is two bytes.</summary>
    /// <param name="value">The value of the function.</param>
    /// <param name="item">The numeric description of the argument's item.</param>
    /// <param name="positions">The length of the item in character positions; a national position counts once.</param>
    /// <param name="bytes">The length of the item in bytes.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfItem(CobolDec value, in NumProfile item, int positions, int bytes) => new(Shape.Item, value, item, positions, bytes);

    /// <summary>The copy of an item whose content may have more digits than an SDIDI holds, under native arithmetic: a 16-byte binary
    /// item (<c>PIC S9(19) COMP-5</c>) holds 39. The returned value is "the content of the argument-1" selected (§2023:15.59.4 RV1), so
    /// the copy keeps every digit and shows what DISPLAY of the item shows. Under a standard mode the returned value is contained in the
    /// mode's intermediate (§2023:15.4.1) and is <see cref="OfItem"/>'s, rounded by its caller.</summary>
    /// <param name="value">The value of the function, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits; below zero for the positions of a trailing P.</param>
    /// <param name="item">The numeric description of the argument's item.</param>
    /// <param name="positions">The length of the item in character positions; a national position counts once.</param>
    /// <param name="bytes">The length of the item in bytes.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfWideItem(CobolWide value, int scale, in NumProfile item, int positions, int bytes) =>
        new(Shape.ExactItem, CobolExact.FromWide(value, scale), item, positions, bytes);

    /// <summary>The temporary is a copy of a numeric literal's field: <paramref name="digits"/> digit positions (every digit the
    /// literal wrote, a leading zero included), <paramref name="scale"/> fraction digits, and a sign position when the literal
    /// wrote a sign.</summary>
    /// <param name="value">The value of the function.</param>
    /// <param name="digits">The number of digits the literal is written with, leading zeros included.</param>
    /// <param name="scale">The number of fraction digits; below zero for the positions of a trailing P.</param>
    /// <param name="signed">Whether the literal is written with a sign.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfLiteral(CobolDec value, int digits, int scale, bool signed)
    {
        NumProfile described = Described(digits, scale, signed);
        return new(Shape.Item, value, described, digits + (signed ? 1 : 0));   // a digit position each, and the written sign's own position
    }

    /// <summary>The temporary is an unsigned integer item of <paramref name="digits"/> digit positions (DATE-OF-INTEGER's eight,
    /// DAY-OF-INTEGER's seven), or of as many as the value has when it has more: the 1989 module's integer date form has no
    /// upper bound on the year, so DATE-OF-INTEGER (3067672) at <c>--std 85</c> is the nine digits 100000101,
    /// and a temporary that dropped its leading digit would show a different date.</summary>
    /// <param name="value">The value of the function.</param>
    /// <param name="digits">The least number of digit positions the item has.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfDigits(CobolDec value, int digits)
    {
        // The integer digits of the (integer) value: its significand's, and an exponent's trailing zeros.
        int written = value.Sig == 0 ? 1
            : DecUnscaled.UAbs(value.Sig).ToString(System.Globalization.CultureInfo.InvariantCulture).Length + Math.Max(value.Exp, 0);
        return OfLiteral(value, Math.Max(digits, written), 0, signed: false);
    }

    /// <summary>The temporary is described by its value (<see cref="DeviceNumber.DeviceFunctionText(CobolDec, bool)"/>).</summary>
    /// <param name="value">The value of the function.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfValue(CobolDec value)
    {
        if (value.IsNonFinite)   // no digits describe it: the floating-point temporary shows it, and holds it as its arithmetic does
            return new(Shape.Float, value, default, sizeof(double), CobolFloat.Display(value.ToDouble()));
        // The description is fixed when the temporary is made - its sign position follows the value's sign at that moment, so ABS of a
        // negative expression is a signed item holding the magnitude, as GnuCOBOL's is. A value of more than 38 digits has no
        // Int128 unscaled form to show an item by; its text is composed from the value, and the description it keeps is the
        // sign position alone (DeviceText), so ABS of a negative 54-digit expression is still a signed item. A value of more
        // than 38 digits that is exact (an argument expression past the Int128 carrier) is OfWide's, which keeps every digit;
        // this member holds the value it is given. The temporary's size (ByteLength, Length) is the storage of the item that
        // description names.
        NumProfile described = DeviceNumber.ReturnedValueProfile(value, out string digits, out int bytes);
        return new(digits.Length <= 38 ? Shape.Item : Shape.Value, value, described, bytes);
    }

    /// <summary>The temporary of a value carried on the exact wide intermediate (<paramref name="value"/> at <paramref name="scale"/>
    /// fraction digits; docs/conformance DOC-A.1-123): an arithmetic expression argument past the
    /// <see cref="Int128"/> carrier, or an exact function's value over one. GnuCOBOL's temporary is arbitrary-precision, so it holds
    /// every digit: <c>FUNCTION ABS (BIG * BIG * K3)</c> shows the 39-digit product, and MAX, MIN and MEDIAN order such values exactly.
    /// A value that fits <see cref="Int128"/> is exactly an SDIDI of at most 39 digits and is <see cref="OfValue"/>'s; a wider one keeps
    /// the description the same rule derives from its digits (<see cref="DeviceNumber.ReturnedValueProfile(CobolWide, int, out string, out int)"/>).</summary>
    /// <param name="value">The value of the function, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits; below zero for the positions of a trailing P.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfWide(CobolWide value, int scale)
    {
        if (value.TryToInt128(out Int128 narrow)) return OfValue(CobolDec.From(narrow, scale));
        return OfExactForm(CobolExact.FromWide(value, scale));
    }

    /// <summary>The temporary of an exact native value, on the wide form or past it (<see cref="CobolExact"/>:
    /// an argument expression in which an exact wide intermediate met an SDIDI-carried operand, an arbitrary-precision value of an
    /// expression past the 256-bit form, a selection or mean over such values): <see cref="OfWide"/> for a value on the wide form, the
    /// same temporary over the arbitrary-precision value for one past it - every digit, as GnuCOBOL's arbitrary-precision temporary
    /// shows it, never the value's 34-digit image - and <see cref="OfValue"/> for one the SDIDI carries. A binary64 is a binary64
    /// temporary: an exact value that is a float item's content or an engine's approximation (<see cref="CobolExact.TryBinary64"/>,
    /// a nested selection's returned content and its negation, which only the run time knows) is <see cref="OfBinary64"/> in
    /// <paramref name="mode"/> or <see cref="OfFloat"/>, as the renderer describes a binary64 it knows at compile time, so an even
    /// <see cref="Median"/> reads the same middle kind on DISPLAY as <c>StatisticalFunctions.MedianExact</c> on COMPUTE.</summary>
    /// <param name="value">The value of the function.</param>
    /// <param name="mode">The rounding of the intermediate results.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfExact(CobolExact value, CobolRounding mode) =>
        !value.TryBinary64(out double binary64) ? OfExactValue(value)
        : value.TryApproximation(out _) ? OfFloat(binary64)
        : OfBinary64(binary64, mode);

    /// <summary><see cref="OfExact"/> of a value that is no binary64.</summary>
    private static FunctionValueField OfExactValue(CobolExact value) =>
        value.IsDec ? OfValue(value.Image)
        : value.TryWide(out CobolWide wide, out int scale) ? OfWide(wide, scale)
        : OfExactForm(value);   // past the 256-bit form, or a wide value at a negative scale that cannot be written out on it

    /// <summary>The temporary of a value of more than 38 digits held exactly, described by its own digits.</summary>
    private static FunctionValueField OfExactForm(CobolExact value)
    {
        NumProfile described = DeviceNumber.ReturnedValueProfile(value, out _, out int bytes);
        return new(value, described, bytes);
    }

    /// <summary>This temporary's value exactly: its own exact value, or its SDIDI value at its own exponent.</summary>
    private CobolExact Exact() => HoldsExact ? _exact : CobolExact.FromDec(_value);

    /// <summary>The one ordering of two temporaries (§2023:8.8.4.2.4 - a comparison of the algebraic values; §2023:15.59.4, §2023:15.63.4, §2023:15.61.4
    /// compare "according to the rules for simple conditions"). Two temporaries neither of which is a wide value are ordered by their
    /// SDIDI values, which are their values. When either is a wide value the pair is ordered by the exact values, never by the wide
    /// value's 34-digit image: the image orders it only against another 34-digit image, and the other temporary may
    /// hold up to 39 exact digits off that grid (an Int128 value <see cref="OfWide"/> hands to <see cref="OfValue"/>), so
    /// <c>MAX (X * Y + C, X * Y + C + 1000)</c> with the first value just under <see cref="Int128.MaxValue"/> and the second just over
    /// it has the second's image below the first. The exact order is <see cref="CobolExact.Compare"/>, the one the native SDIDI lane's
    /// selections take over the same mixed carriers, so DISPLAY and an operand select the same argument.</summary>
    private static int Compare(in FunctionValueField a, in FunctionValueField b) =>
        !a.HoldsExact && !b.HoldsExact
            ? CobolDec.Compare(a._value, b._value)
            : CobolExact.Compare(a.Exact(), b.Exact());

    /// <summary>The temporary is a function's binary64 result: it shows the shortest round-trip image and orders by the value that
    /// image names (<c>CobolDec.FromApproximation</c>, the lift of an engine-produced approximation). It is the 8 bytes of a binary64
    /// item (<see cref="ByteLength"/>).</summary>
    /// <param name="value">The value of the function.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfFloat(double value) =>
        new(Shape.Float, double.IsInfinity(value) ? CobolDec.Infinite(value) : CobolDec.FromApproximation(value), default, sizeof(double), CobolFloat.Display(value));

    /// <summary>A binary64 the program computed (an expression such as <c>F + 0</c>): no approximation, so it orders by its exact value
    /// (<see cref="CobolDec.FromBinary64"/> in <paramref name="mode"/>, the lift <c>DecOperandExact</c> gives the same operand on
    /// COMPUTE) and shows the shortest image of its own DISPLAY. A pair holding it is ordered as COMPUTE orders it.</summary>
    /// <param name="value">The value of the function.</param>
    /// <param name="mode">The rounding of the intermediate results.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfBinary64(double value, CobolRounding mode) =>
        new(Shape.Float, CobolDec.OfNative(value, mode), default, sizeof(double), CobolFloat.Display(value));

    /// <summary>A floating-point item argument: it orders by its exact value (<paramref name="exactValue"/>, the data item's one
    /// SDIDI lift, never an approximation) and shows the image its own DISPLAY writes (a binary32 item's shortest binary32
    /// round-trip, not its binary64 widening). The temporary copies the item, so it has the item's <paramref name="bytes"/>
    /// (4 for a binary32 item, 8 for a binary64 one; a floating-point item is never national, so its positions are its bytes).</summary>
    /// <param name="exactValue">The exact value of the floating-point item.</param>
    /// <param name="item">The numeric description of the argument's item.</param>
    /// <param name="image">The characters DISPLAY writes for the item.</param>
    /// <param name="bytes">The length of the item in bytes.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfFloatItem(CobolDec exactValue, in NumProfile item, string image, int bytes) =>
        new(Shape.Float, exactValue, item, bytes, image);

    /// <summary><see cref="OfFloatItem(CobolDec, in NumProfile, string, int)"/> under native arithmetic, whose infinity is the native one
    /// (<see cref="CobolDec.OfNative"/>).</summary>
    /// <param name="content">The content of the floating-point item.</param>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="item">The numeric description of the argument's item.</param>
    /// <param name="image">The characters DISPLAY writes for the item.</param>
    /// <param name="bytes">The length of the item in bytes.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField OfNativeFloatItem(double content, CobolRounding mode, in NumProfile item, string image, int bytes) =>
        OfFloatItem(CobolDec.OfNative(content, mode), item, image, bytes);

    /// <summary>The same description holding the magnitude of the value (§2023:15.7.1 - ABS returns the absolute value of its
    /// argument; GnuCOBOL stores it in a copy of the argument's item, so the sign stays a position of the item and shows
    /// <c>+</c> in a signed one).</summary>
    [GeneratedCodeCallable]
    public FunctionValueField Abs() => _shape switch
    {
        Shape.Float => new(Shape.Float, new CobolDec(Int128.Abs(_value.Sig), _value.Exp), _item, _positions, _bytes, _image![0] == '-' ? _image[1..] : _image),
        Shape.Exact or Shape.ExactItem => new(_shape, _exact.Sign < 0 ? CobolExact.Negate(_exact) : _exact, _item, _positions, _bytes),
        _ => new(_shape, new CobolDec(Int128.Abs(_value.Sig), _value.Exp), _item, _positions, _bytes),
    };

    /// <summary>§2023:15.59.4 RV1 - the content of the argument having the greatest value; 2) - the leftmost one when several are equal
    /// (a later argument of equal value does not replace it, so the temporary is the first one's item).</summary>
    /// <param name="arguments">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField Max(params ReadOnlySpan<FunctionValueField> arguments)
    {
        IntrinsicArguments.RequireArguments(arguments.Length, "MAX");   // an ALL subscript over no occurrence (§2023:15.3)
        FunctionValueField best = arguments[0];
        for (int i = 1; i < arguments.Length; i++)
            if (Compare(arguments[i], best) > 0) best = arguments[i];
        return best;
    }

    /// <summary>§2023:15.63.4 RV1 - the content of the argument having the least value; 2) - the leftmost one when several are equal.</summary>
    /// <param name="arguments">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField Min(params ReadOnlySpan<FunctionValueField> arguments)
    {
        IntrinsicArguments.RequireArguments(arguments.Length, "MIN");
        FunctionValueField best = arguments[0];
        for (int i = 1; i < arguments.Length; i++)
            if (Compare(arguments[i], best) < 0) best = arguments[i];
        return best;
    }

    /// <summary>§2023:15.61.4 - an odd count returns the content of the middle argument of the sorted list (equal values keep their
    /// written order, so the first of a run is the earlier one); an even count returns the arithmetic mean of the two middle
    /// values, a value with no item of its own. A binary64 mean is a float item's content on both channels:
    /// <see cref="OfBinary64"/> in <paramref name="mode"/>, ordered by its exact value as <c>StatisticalFunctions.MedianExact</c>'s
    /// <see cref="CobolExact.FromBinary64"/> orders it, never <see cref="OfFloat"/>'s shortest image.</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="arguments">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField Median(CobolRounding mode, params ReadOnlySpan<FunctionValueField> arguments)
    {
        (FunctionValueField low, FunctionValueField high, bool even) = MedianMiddles(arguments);
        if (!even) return low;
        // The mean is the one value every native channel gives (§2023:15.61.4 RV2, §2023:15.4.1),
        // so DISPLAY shows what COMPUTE stores. When a middle value is binary64 the function's equivalent expression is evaluated in
        // binary64 (docs/conformance DOC-A.1-92b), as the renderer's float lane and StatisticalFunctions.MedianExact forms it: the mean
        // of the two middles, each as its double; a binary64 elsewhere in the list is no operand of the mean. Otherwise it is the exact sum
        // times the exact one half, whatever form the sum takes (a sum truncated at 34 digits and then halved can be 4.5 units off in its 34th
        // digit, and then MEDIAN (A B) = (A + B) / 2 would be true on COMPUTE alone). Under a standard mode the mean is the SDIDI's
        // (<see cref="MedianStandard"/>).
        if (low._shape == Shape.Float || high._shape == Shape.Float)
            return OfBinary64(StatisticalFunctions.MedianReal(low.Double(), high.Double()), mode);
        return OfExactValue(CobolExact.Mul(CobolExact.Add(low.Exact(), high.Exact()), CobolExact.From(5, 1)));
    }

    /// <summary>This temporary's value as a binary64, nearest-even (a float temporary's own double, whose SDIDI lift round-trips).</summary>
    private double Double() => FloatResultant.FromExact(Exact(), CobolRounding.NearestEven, single: false);

    /// <summary>MEDIAN under a STANDARD arithmetic mode (§2023:15.61.4 RV2): the mean of the two middle values is the arithmetic expression
    /// <c>(A + B) / 2</c> whose every step is an SDIDI (§2023:15.4.1), rounded by the mode's intermediate rounding
    /// (<paramref name="mode"/>) exactly as <c>StatisticalFunctions.MedianDec</c> forms it for COMPUTE, so DISPLAY shows what COMPUTE stores
    /// (the exact mean of <see cref="Median"/> would show a 35th digit the standard form cannot hold).</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="arguments">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static FunctionValueField MedianStandard(CobolRounding mode, params ReadOnlySpan<FunctionValueField> arguments)
    {
        (FunctionValueField low, FunctionValueField high, bool even) = MedianMiddles(arguments);
        if (!even) return low;
        return OfValue(CobolDec.Div(CobolDec.Add(low._value, high._value, mode), CobolDec.From(2, 0), mode));
    }

    /// <summary>The middle of the stable-sorted list (an odd count: <c>low</c>, and <c>even</c> is false) or its two middles.</summary>
    private static (FunctionValueField Low, FunctionValueField High, bool Even) MedianMiddles(ReadOnlySpan<FunctionValueField> arguments)
    {
        IntrinsicArguments.RequireArguments(arguments.Length, "MEDIAN");
        FunctionValueField[] sorted = arguments.ToArray();
        for (int i = 1; i < sorted.Length; i++)   // insertion sort: stable, and the lists are short
        {
            FunctionValueField x = sorted[i];
            int j = i - 1;
            while (j >= 0 && Compare(sorted[j], x) > 0) { sorted[j + 1] = sorted[j]; j--; }
            sorted[j + 1] = x;
        }
        int n = sorted.Length;
        return (n & 1) == 1 ? (sorted[n / 2], sorted[n / 2], false) : (sorted[n / 2 - 1], sorted[n / 2], true);
    }

    /// <summary>The characters DISPLAY writes for this temporary. <paramref name="commaMode"/> is the unit's decimal separator
    /// (§2023:12.3.7.4 GR14); a binary64 image keeps its period, as a floating-point item's does.</summary>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    [GeneratedCodeCallable]
    public string DeviceText(bool commaMode) => _shape switch
    {
        Shape.Float => _image!,
        // The magnitude is a UInt128: an unsigned 16-byte item holds up to 2^128 - 1, past the Int128 whose digits DISPLAY would cut.
        Shape.Item => DeviceNumber.DisplayDecimal(_value.Sig < 0, _value.ToUnscaledMagnitude(_item.FractionDigits, CobolRounding.Truncation, checkedTransfer: false), _item, commaMode),
        Shape.ExactItem => DeviceNumber.DisplayDecimal(_exact.Sign < 0, _exact.MagnitudeDigits(), _item, commaMode),
        Shape.Exact => DeviceNumber.DeviceFunctionText(_exact, _item.Signed, commaMode),
        _ => DeviceNumber.DeviceFunctionText(_value, _item.Signed, commaMode),
    };

    private static NumProfile Described(int digits, int scale, bool signed) => new()
    {
        Digits = digits,
        FractionDigits = scale,
        Signed = signed,
        SignKind = NumericSign.LeadingSeparate,
        Truncation = NumericTruncation.DigitCount,
        ByteForm = NumericByteForm.Zoned,
    };
}
