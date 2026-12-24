// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;


namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The fully-parsed content of a source unit's OPTIONS paragraph (ISO/IEC 1989:2023 §2023:11.9), captured once at bind
/// time and exposed program-wide so every later pass can read it. Every field has a consumer: ARITHMETIC +
/// INTERMEDIATE ROUNDING drive the numeric engine's standard-decimal SDIDI path (NumericRenderer.StandardDecimal
/// → CobolDec, §2023:8.8.1.5), DEFAULT ROUNDED sets the bare-ROUNDED mode (§2023:11.9.6), FLOAT-BINARY supplies the implied
/// endianness of a standard binary floating-point item (DataBinder → PicInfo.FloatItem, §2023:11.9.8) and INITIALIZE
/// sets the section-background fill (StorageFormPass / InitialStateBackground, §2023:11.9.10).
/// <para>⛔ A clause that cannot change a program has NO field: ENTRY-CONVENTION is screened by
/// <c>OptionsBinder.ScreenEntryConvention</c> down to its one admissible value, COBOL, which is also the implied
/// convention (§2023:11.9.7.4 GR4c), and FLOAT-DECIMAL is declined (COBOL2424). A producer-only field is a clause
/// the program wrote, accepted in silence, that changes nothing; <c>OptionsModelConsumerDriftTests</c> fails on
/// one.</para>
/// </summary>
/// <remarks>An absent OPTIONS paragraph (or an absent clause) yields the ISO-implied default — see
/// <see cref="Default"/>. The model carries the program's <i>intent</i>; whether a clause is yet <i>applied</i> is the
/// consuming feature's concern.</remarks>
public sealed record OptionsModel
{
    /// <summary>ARITHMETIC clause (§2023:11.9.5). Default <see cref="ArithmeticMode.Native"/> when absent (§2023:11.9.5.2 GR4).</summary>
    public ArithmeticMode Arithmetic { get; init; } = ArithmeticMode.Native;

    /// <summary>DEFAULT ROUNDED clause (§2023:11.9.6) — the rounding mode applied to a bare <c>ROUNDED</c> phrase that omits
    /// its own MODE. Default <see cref="CobolRounding.NearestAwayFromZero"/> when absent (§2023:11.9.6.3 GR2).</summary>
    public CobolRounding DefaultRounding { get; init; } = CobolRounding.NearestAwayFromZero;

    /// <summary>FLOAT-BINARY clause endianness (§2023:11.9.8). <see cref="FloatEndianness.Unspecified"/> when absent (the
    /// implementor default applies).</summary>
    public FloatEndianness FloatBinaryEndianness { get; init; } = FloatEndianness.Unspecified;

    // No FLOAT-DECIMAL clause fields (§2023:11.9.9): the clause is declined and accepted inert (COBOL2424,
    // OptionsBinder.DeclineFloatDecimal) because the standard decimal floating-point usages it configures are not
    // provided (Annex A.3 items 13 and 19).

    /// <summary>The phrase the INTERMEDIATE ROUNDING clause (§2023:11.9.11) writes; null when the clause is absent.</summary>
    public CobolRounding? WrittenIntermediateRounding { get; init; }

    /// <summary>The INTERMEDIATE ROUNDING phrase in effect: the one written, else the one the mode of arithmetic implies.
    /// NEAREST-AWAY-FROM-ZERO under standard-decimal arithmetic (§2023:11.9.11.2 GR3a). Under ARITHMETIC IS STANDARD the
    /// 2014 rules say "specified or implied" of two phrases (§2014:8.8.1.3.1.3.1, §2014:8.8.1.3.1.3.4) and name neither as the
    /// implied one: TRUNCATION, by the determination D-STANDARD-INTERMEDIATE-ROUNDING (docs/conformance/3).</summary>
    public CobolRounding IntermediateRounding => WrittenIntermediateRounding
        ?? (Arithmetic == ArithmeticMode.Standard ? CobolRounding.Truncation : CobolRounding.NearestAwayFromZero);

    /// <summary>INITIALIZE clause (§2023:11.9.10) — the section-background fill applied at allocation; null when absent.</summary>
    public OptionsInitialize? Initialize { get; init; }

    /// <summary>The all-defaults model used when a source unit has no OPTIONS paragraph (every ISO-implied default).</summary>
    public static readonly OptionsModel Default = new();

    /// <summary>⛔ THE MODEL IN FORCE FOR ONE OPERATION: this model, except that under ARITHMETIC IS STANDARD an
    /// operation with a native operand (<paramref name="nativeOperation"/>, <c>NativeArithmeticOperations.IsOwnOperation</c> and
    /// <c>UsesNativeArithmetic</c>; for a statement as a whole, <c>StatementUsesNativeArithmetic</c>) is evaluated by native arithmetic — §2002:8.8.1.2 "It
    /// will also be in effect when the ARITHMETIC IS STANDARD clause is specified and certain operations use data items as
    /// indicated in 8.8.1.3"; §2002:8.8.1.3 and §2014:8.8.1.3 "the techniques used shall be those specified for native
    /// arithmetic". STANDARD exists only in those two editions (refused at 2023, COBOL0807), and both carry the rule,
    /// so it asks no edition. The binder (<c>BinderContext.Options</c>) and the emitter (<c>EmitContext.CurrentOptions</c>)
    /// each read the model through here, with the flag decided for the statement (<c>StatementBinder.BindStatement</c>,
    /// <c>BoundStatement.NativeArithmeticOperation</c>) and, inside it, for each operation of its own
    /// (<c>BinderContext.OperationArithmetic</c>, <c>BoundExpr.NativeArithmeticOperation</c>).</summary>
    public OptionsModel InForce(bool nativeOperation) =>
        nativeOperation && Arithmetic == ArithmeticMode.Standard ? this with { Arithmetic = ArithmeticMode.Native } : this;
}

/// <summary>The ARITHMETIC clause mode (§2023:11.9.5.1). <see cref="Standard"/> is the ISO/IEC 1989:2002 standardized
/// mode (NATIVE|STANDARD was the 2002 clause), designated obsolete by 2014 and removed by 2023 (Annex E.2
/// item 21) in favor of <see cref="StandardBinary"/>/<see cref="StandardDecimal"/>; the CCVS still writes it.</summary>
public enum ArithmeticMode { Native, Standard, StandardBinary, StandardDecimal }

/// <summary>Facts the standard states PER ARITHMETIC MODE. One table per fact, exhaustive over
/// <see cref="ArithmeticMode"/>, so adding a mode is a compile-or-drift-test failure rather than a silent
/// fall-through to whatever the old ternary's else-branch happened to be.</summary>
public static class ArithmeticModes
{
    /// <summary>The NUMVAL-family digit cap — the number of digits beyond which §2023:15.93.4 RV1b / §2023:15.94.4 RV1b
    /// report the next digit's position as the first character in error. The standard states it per mode, in
    /// three sub-notes of the same rule: <b>2)</b> "If native arithmetic is in effect, because the character in
    /// error for an argument that is greater than 31 digits is the 32nd digit…"; <b>3)</b> "If standard-binary
    /// arithmetic is in effect, and the argument has more than 35 digits…"; <b>4)</b> "If standard-decimal
    /// arithmetic is in effect, and the argument has more than 34 digits…".
    ///
    /// <para><see cref="ArithmeticMode.Standard"/> (the 2002 mode, removed by 2023) takes 31 in both editions that have it: 2002
    /// writes one cap for every mode, "digit is a string of one to 31 digits" (§2002:15.54.2 AR1), and 2014 names standard arithmetic
    /// beside native in the sub-note, "If either standard arithmetic or native arithmetic is in effect, because the character in error
    /// for an argument that is greater than 31 digits is the 32nd digit" (§2014:15.86.3 RV1). Its 32-digit standard intermediate data
    /// item is the value's carrier, not the argument's limit (not 34, STANDARD-DECIMAL's cap).</para>
    ///
    /// <para>⛔ <see cref="ArithmeticMode.StandardBinary"/>'s 35 is UNREACHABLE and is written down anyway. The
    /// mode is declined at bind (<c>OptionsBinder.ArithmeticOf</c> → COBOL0806), so no compilation can carry
    /// it this far — but a table with a hole is a table that answers a question it has never been asked, and the
    /// previous shape here was a two-state ternary whose else-branch silently gave standard-binary the NATIVE
    /// cap. Recording the spec's real value keeps the double defence honest: the mode is rejected, AND if it
    /// ever were not, this lane would not quietly emit the wrong number.
    /// <c>ArithmeticModeTableTests</c> asserts the table is exhaustive over the enum.</para></summary>
    public static int NumvalDigitCap(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native => 31,            // §2023:15.93.4 RV1b sub-note 2
        ArithmeticMode.Standard => 31,          // §2002:15.54.2 AR1, §2014:15.86.3 RV1 NOTE 2 (see the remark above)
        ArithmeticMode.StandardBinary => 35,    // §2023:15.93.4 RV1b sub-note 3 — unreachable; declined at bind
        ArithmeticMode.StandardDecimal => 34,   // §2023:15.93.4 RV1b sub-note 4
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no §2023:15.93.4 r1b digit cap for this mode"),
    };

    /// <summary>The significant digits of the standard-decimal intermediate data item, decimal128 (§2023:8.8.1.5.2 NOTE 2, "a maximum
    /// precision of 34 decimal digits"). ⛔ The one spelling of the number: the SDIDI lift (<c>NumericRenderer</c>) and the type 6 screen
    /// read it.</summary>
    public const int SdidiDigits = 34;

    /// <summary>⛔ HOW MANY SIGNIFICANT DIGITS AN INTERMEDIATE KEEPS UNDER THE MODE, or null where it keeps every integer digit. The type 6 screen asks it: an expression whose intermediates carry fraction digits beyond it is not exact
    /// under that arithmetic, so it is not shown to be an integer.
    /// <list type="bullet">
    /// <item>NATIVE — null: the implementor's intermediates widen to the exact carrier past the scaled one (numeric design D2); only a nested quotient's guard digits bound it (<c>CobolNum.NestedQuotientScale</c>), in every mode.</item>
    /// <item>STANDARD (2002) — 32: "a precision of 32 decimal digits" (§2002:8.8.1.3.1.1; <c>CobolDec.SidiDigits</c>).</item>
    /// <item>STANDARD-DECIMAL — 34 (<see cref="SdidiDigits"/>, §2023:8.8.1.5.2).</item>
    /// <item>STANDARD-BINARY — declined at bind (COBOL0806), so no compilation asks; asked anyway it fails loudly.</item>
    /// </list></summary>
    public static int? IntermediateSignificantDigits(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native => null,
        ArithmeticMode.Standard => CobolDec.SidiDigits,
        ArithmeticMode.StandardDecimal => SdidiDigits,
        ArithmeticMode.StandardBinary => throw new InvalidOperationException(
            "ARITHMETIC IS STANDARD-BINARY is declined at bind (COBOL0806); no expression is evaluated under it"),
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no intermediate precision for this mode"),
    };

    /// <summary>⛔ THE ONE RULE OF the decimal engine's mode under the options in force: the INTERMEDIATE ROUNDING clause's, and under ARITHMETIC
    /// IS STANDARD truncation (§2002:8.8.1.3.2 cuts each result to 32 digits) unless the clause says PROHIBITED (§2014:8.8.1.3.1.3.3).</summary>
    public static CobolRounding IntermediateRoundingOf(OptionsModel options) =>
        options.Arithmetic == ArithmeticMode.Standard && options.IntermediateRounding != CobolRounding.Prohibited
            ? CobolRounding.Truncation
            : options.IntermediateRounding;

    /// <summary>⛔ A FUNCTION'S RETURNED VALUE THE BINDER COMPUTED, AS THE MODE'S INTERMEDIATE HOLDS IT: under a standard mode "the returned value for
    /// numeric and integer functions is contained in a temporary standard data item in the intermediate form defined for the arithmetic mode in effect"
    /// (§2023:15.4.1, §2014:15.4.1, §2002:15.3.1), so HIGHEST-ALGEBRAIC of a 16-byte unsigned binary item is 2**128 - 1 rounded to the 34 digits of the
    /// SDIDI (§2023:8.8.1.5.2 GR1) - the NOTE of §2023:15.43.1 sends a program that wants the exact extreme to the SET statement. <paramref name="text"/> is a
    /// canonical literal of either form, and so is the result; one the intermediate holds comes back as it is. Under INTERMEDIATE
    /// ROUNDING IS PROHIBITED an inexact value leaves the result undefined (§2023:11.9.11.2 GR3d): the text stays, and an arithmetic or relational
    /// operand raises EC-SIZE-TRUNCATION where it converts it.</summary>
    public static string ReturnedValueText(string text, OptionsModel options)
    {
        if (!IsDecimalEngine(options.Arithmetic) || !NumericLiteral.TryParse(text, out var parts) || !parts.TryExponent(out int exponent)) return text;
        var mode = IntermediateRoundingOf(options);
        string digits = parts.Digits.TrimStart('0');
        if (digits.Length <= IntermediateSignificantDigits(options.Arithmetic) || mode == CobolRounding.Prohibited
            || !UInt128.TryParse(digits, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out UInt128 magnitude))
            return text;
        var held = CobolDec.FromUnsigned(magnitude, parts.Scale - exponent, mode);
        if (options.Arithmetic == ArithmeticMode.Standard) held = held.ToSidi(mode);
        string rounded = held.Sig.ToString(System.Globalization.CultureInfo.InvariantCulture);
        string significand = parts.IsFloating ? $"{rounded[0]}.{(rounded.Length > 1 ? rounded[1..] : "0")}E{held.Exp + rounded.Length - 1:+0;-0}"
            : held.Exp >= 0 ? rounded + new string('0', held.Exp)
            : rounded.PadLeft(1 - held.Exp, '0').Insert(Math.Max(rounded.Length, 1 - held.Exp) + held.Exp, ".");
        return parts.Negative ? "-" + significand : significand;
    }

    /// <summary>⛔ THE MAGNITUDE PAST WHICH TEST-NUMVAL-F REPORTS THE EXPONENT'S FIRST DIGIT, as the largest admitted ADJUSTED
    /// exponent (the exponent of the most significant digit), or null where the edition and mode state no such leg. §2014:15.88.3 RV1 NOTE 6: "If standard arithmetic, standard-decimal arithmetic, or standard-binary arithmetic is
    /// in effect, and the magnitude of the numeric value in the argument exceeds the capacity of the standard intermediate data
    /// item used for that mode of arithmetic, the returned value is the position of the first digit of the exponent" (2023 the
    /// same for the two modes it keeps). 2002 has no such note (§2002:15.77.3 RV1 NOTE 2 names only the significand's 32nd and the
    /// exponent's 4th digit), so the leg is an edition edge (<see cref="DialectBehavior.NumvalFExponentRules"/>).
    /// <list type="bullet">
    /// <item>NATIVE — null: the note names only the standard modes.</item>
    /// <item>STANDARD — 999 from 2014: the standard intermediate data item reaches 10^1000 − 10^968 (§2014:8.8.1.3.1.1), and a
    /// significand of at most 31 digits (<see cref="NumvalDigitCap"/>) is below that bound exactly when its adjusted exponent is
    /// at most 999. Null at 2002.</item>
    /// <item>STANDARD-DECIMAL — 6144, the SDIDI's (§2023:8.8.1.5.2 NOTE 2; at most 34 significand digits are exact in it).</item>
    /// <item>STANDARD-BINARY — declined at bind (COBOL0806); asked anyway it fails loudly.</item>
    /// </list></summary>
    public static int? NumvalFCapacityExponent(ArithmeticMode mode, int editionYear) => mode switch
    {
        ArithmeticMode.Native => null,
        ArithmeticMode.Standard => DialectBehaviors.IsActive(DialectBehavior.NumvalFExponentRules, editionYear) ? 999 : null,
        ArithmeticMode.StandardDecimal => 6144,
        ArithmeticMode.StandardBinary => throw new InvalidOperationException(
            "ARITHMETIC IS STANDARD-BINARY is declined at bind (COBOL0806); no TEST-NUMVAL-F is evaluated under it"),
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no TEST-NUMVAL-F capacity for this mode"),
    };

    /// <summary>The cap the runtime assumes when the emitted call omits the argument — the native one. Kept
    /// beside the table so "which value means omit" cannot drift away from "what the table says native is".</summary>
    public const int DefaultDigitCap = 31;

    /// <summary>⛔ THE ONE SPELLING OF "this mode's arithmetic runs on the decimal engine's carrier".
    /// <see cref="ArithmeticMode.Standard"/> — the 2002 mode, obsolete 2014, removed 2023 — is NOT a third engine: it
    /// routes to the same <c>CobolDec</c> carrier as STANDARD-DECIMAL (<c>NumericRenderer.StandardDecimal</c>,
    /// <c>DataBinder.BindDeclarations</c>), but not to its MODEL: its standard intermediate data item holds 32 digits,
    /// truncated per operation (§2002:8.8.1.3.1.1, §2002:8.8.1.3.2), which <c>NumericRenderer.StandardIntermediate</c>
    /// and <c>CobolDec.ToSidi</c> add over the carrier.
    /// <para>The set has one home: a copy that names STANDARD-DECIMAL alone makes
    /// <c>01 EA PIC 9(3)E+999.</c> under <c>OPTIONS. ARITHMETIC IS STANDARD.</c> (<c>--std 2014</c>) fail with
    /// "COBOL1660 … outside the native (binary64) intermediate's range" although the identical entry under
    /// STANDARD-DECIMAL compiles and prints <c>999E+999</c>: one arithmetic mode, two contradictory bounds.
    /// <c>ArithmeticModeTableTests</c> holds the set to one home (and to this accessor by a drift test).</para></summary>
    public static bool IsDecimalEngine(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native => false,
        ArithmeticMode.Standard => true,         // the 2002 mode — the SAME SDIDI engine (see the remark)
        ArithmeticMode.StandardBinary => false,  // SBIDI, §2023:8.8.1.4.2 — unreachable; declined at bind (COBOL0806)
        ArithmeticMode.StandardDecimal => true,  // SDIDI, §2023:8.8.1.5.2
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no engine classification for this mode"),
    };

    /// <summary>The DECIMAL EXPONENT bounds of the mode's intermediate data item, as the §2023:8.8.4.4.4 GR3 l
    /// IN-ARITHMETIC-RANGE test (§2023:15.43.4 RV1 / §2023:15.58.4 RV1 / §2023:15.83.4 RV1) measures a data description's extremes
    /// against them.
    /// <para>⛔ <c>Farthest</c> IS A STRICT UPPER DECADE BOUND, NOT THE LARGEST MAGNITUDE'S OWN EXPONENT — it is
    /// the largest f for which every magnitude the caller can present below 10^f is in range, which is what the
    /// caller's own over-approximation (<c>intDigits + fm.MaxExp</c>, an "exponent the magnitude is strictly
    /// below") needs to be compared against. That is why the SDIDI row reads 6145 and not 6144: decimal128's
    /// maximum is (1 − 10⁻³⁴)·10^6145, i.e. 9.999…E+6144 with 34 nines, so the all-nines extremes this test
    /// receives sit just under 10^6145. Binary64 reads 308 rather than 309 for the mirror reason — its maximum
    /// leads with 1.797, so 9.99E+308 is NOT representable and a bound of 309 would admit it. This summary used
    /// to say "the decimal exponent of the largest representable magnitude", which is a floor(log₁₀) rule the
    /// SDIDI rows do not obey, and no single floor/ceil rule describes all four.</para>
    /// <para>⚠ AND THE COLUMN IS READ UNDER TWO CONVENTIONS. <c>IntrinsicBinder</c>'s float-EDITED arm supplies
    /// <c>intDigits + fm.MaxExp</c> (the strict upper bound above); its float-ITEM arm supplies the carrier's
    /// EXACT magnitude exponent ({28, 38, 308}). Nothing separates them today — §2023:13.18.40.4 GR13 b caps the
    /// exponent part at four digit positions and §2023:13.18.40.3 SR15 the significand at 36, so the edited arm's
    /// reachable values are confined to [9,45] ∪ [99,135] ∪ [999,1035] ∪ [9999,10035] and 6144/6145 (and
    /// 308/309) are behaviourally interchangeable. If the ITEM arm ever gains a TRUE decimal128 carrier row it
    /// must be written 6144, its exact magnitude exponent, NOT 6145.</para>
    /// <para><c>Closest</c> is the EXACT decimal exponent of the smallest nonzero magnitude — exact for every
    /// row because that value is a power of ten in each format.</para>
    /// <list type="bullet">
    /// <item>NATIVE — the implementor-defined intermediate is IEEE binary64 (numeric design D16): 1.797E+308 down
    /// to 4.94E−324.</item>
    /// <item>STANDARD / STANDARD-DECIMAL — the SDIDI. §2023:8.8.1.5.2 NOTE 2: the range is ±9.999…E+6144 "with a maximum
    /// precision of 34 decimal digits; the smallest positive nonzero value is 1.0E-6176".</item>
    /// <item>STANDARD-BINARY — the SBIDI. §2023:8.8.1.4.2 NOTE 3: ±(2**16384 − 2**16271) ≈ 1.19E+4932, and "the smallest
    /// positive nonzero value is 2**-16494" ≈ 6.5E−4966. UNREACHABLE (declined at bind), recorded anyway for the
    /// same reason <see cref="NumvalDigitCap"/> records its 35: a table with a hole answers a question it has never
    /// been asked, and the shape this replaced was a two-state ternary whose else-branch silently gave every
    /// non-STANDARD-DECIMAL mode the NATIVE bounds.</item>
    /// </list></summary>
    public static (int Farthest, int Closest) IntermediateExponentRange(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native => (308, -324),           // binary64 (numeric design D16)
        ArithmeticMode.Standard => (6145, -6176),       // the SDIDI — same engine as STANDARD-DECIMAL
        ArithmeticMode.StandardBinary => (4932, -4966), // SBIDI, §2023:8.8.1.4.2 NOTE 3 — unreachable; declined at bind
        ArithmeticMode.StandardDecimal => (6145, -6176),// SDIDI, §2023:8.8.1.5.2 NOTE 2
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no intermediate exponent range for this mode"),
    };

    /// <summary>The mode's intermediate data item's own extreme MAGNITUDES, as exact decimal literal text — "the
    /// value farthest away from zero permitted by the specifications appropriate to the mode of arithmetic" and
    /// its nearest-to-zero twin, which ISO §2023:14.9.39.4 GR32b and GR36 b) compare an item's extremes against for
    /// the SET Format 15 IN-ARITHMETIC-RANGE phrase.
    /// <para>⛔ DISTINCT FROM <see cref="IntermediateExponentRange"/>, and the pair must not be conflated: that
    /// one is a strict DECADE BOUND for a well-formedness SCREEN (its SDIDI row reads 6145 precisely because no
    /// representable value has that exponent), so using it as a VALUE would store 10^6145 — a magnitude the
    /// intermediate cannot hold. These are the representable extremes themselves.</para>
    /// <para>⚠ EVERY ROW IS CURRENTLY UNREACHABLE AS A CLAMP and is written anyway, exactly as
    /// <see cref="NumvalDigitCap"/>'s standard-binary row is. GR32 b/GR36 b take whichever bound is closer to /
    /// farther from zero, and for every data description WiseOwl COBOL can declare today the ITEM's bound wins or
    /// ties: the widest declarable carrier is binary64, whose extremes ARE the native row below, and the
    /// standard modes' SDIDI is wider still. The clamp bites the moment a wider carrier lands — a true IEEE
    /// binary128 <c>FLOAT-BINARY-128</c> reaches 1.19E+4932, past the native intermediate — and then it bites
    /// automatically rather than needing to be remembered.</para>
    /// <list type="bullet">
    /// <item>NATIVE — IEEE binary64 (numeric design D16): ±1.7976931348623157E+308, smallest nonzero (subnormal)
    /// 4.94…E−324.</item>
    /// <item>STANDARD / STANDARD-DECIMAL — the SDIDI, §2023:8.8.1.5.2 NOTE 2: ±9.999…E+6144 at 34 digits of precision,
    /// smallest positive nonzero 1.0E−6176.</item>
    /// <item>STANDARD-BINARY — the SBIDI, §2023:8.8.1.4.2 NOTE 3: ±(2**16384 − 2**16271), smallest positive nonzero
    /// 2**−16494. Declined at bind (COBOL0806), recorded for the same reason as above.</item>
    /// </list></summary>
    public static (string Farthest, string Nearest) IntermediateExtremes(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native =>
            ("1.7976931348623157E+308", "4.940656458412465441765687928682214E-324"),
        ArithmeticMode.Standard or ArithmeticMode.StandardDecimal =>
            ("9.999999999999999999999999999999999E+6144", "1E-6176"),
        ArithmeticMode.StandardBinary =>
            ("1.189731495357231765085759326628007E+4932", "6.475175119438025110924438958227646E-4966"),
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no intermediate extremes for this mode"),
    };

    /// <summary>How a diagnostic NAMES the mode's intermediate data item. Beside the bounds so a message can never
    /// describe a compilation as "native (binary64)" while screening it against the SDIDI's numbers, which is
    /// exactly what the two drifted copies did.</summary>
    public static string IntermediateName(ArithmeticMode mode) => mode switch
    {
        ArithmeticMode.Native => "native (binary64)",
        ArithmeticMode.Standard => "standard-decimal",          // ARITHMETIC IS STANDARD routes to the SDIDI
        ArithmeticMode.StandardBinary => "standard-binary",
        ArithmeticMode.StandardDecimal => "standard-decimal",
        _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, "no intermediate name for this mode"),
    };
}

/// <summary>Endianness of a standard binary floating-point usage (the OPTIONS FLOAT-BINARY clause, §2023:11.9.8, and the
/// USAGE clause's own endianness-phrase, §2023:13.18.60.2).</summary>
public enum FloatEndianness { Unspecified, HighOrderLeft, HighOrderRight }

/// <summary>Encoding of a standard decimal floating-point usage, as the USAGE clause's own encoding-phrase states it
/// (§2023:13.18.60.2). The OPTIONS FLOAT-DECIMAL clause's phrase is not read: the clause is declined (COBOL2424).</summary>
public enum FloatEncoding { Unspecified, BinaryEncoding, DecimalEncoding }

/// <summary>The INITIALIZE clause (§2023:11.9.10): which sections' background is set, and to what fill character.</summary>
/// <param name="Sections">The sections to initialize (ALL ⇒ all three, §2023:11.9.10.4 GR1).</param>
/// <param name="Fill">The fill kind.</param>
/// <param name="FillLiteral">The literal text when <paramref name="Fill"/> is <see cref="OptionsFill.Literal"/>.</param>
/// <param name="LiteralFillChar">
/// The BYTE of literal-1 (§2023:11.9.10.4 GR5c), decoded and validated ONCE at bind time; null for every other
/// fill kind. Bind time is where this belongs because §2023:11.9.10.3 SR1 — "Literal-1 shall specify a one-byte
/// hexadecimal-alphanumeric literal" — is a SYNTAX rule, and this is its diagnostic site.
/// <para>⛔ ONLY the literal arm is resolved here. GR5's four FIGURATIVE arms are NOT, because HIGH-VALUES and
/// LOW-VALUES are not compile-time constants: §2023:8.3.3.6.4 GR6 makes the high-value format "the character … that
/// has the highest ordinal position in the program collating sequence", so the character depends on
/// OBJECT-COMPUTER's PROGRAM COLLATING SEQUENCE. The compiler already has exactly one definition of that fact —
/// <c>FigurativeConstants.FillChar</c> — and <c>InitialStateBackground</c> resolves GR5 a/b/d/e through it.
/// A second map here would let the ALLOCATE arm fill with U+FFFF while every other
/// HIGH-VALUE in the compiler is U+00FF (the reason this parameter is the
/// literal alone).</para>
/// </param>
public sealed record OptionsInitialize(OptionsSections Sections, OptionsFill Fill, string? FillLiteral,
                                       char? LiteralFillChar)
{
    /// <summary>False when literal-1 was rejected by §2023:11.9.10.3 SR1 — a rejected clause behaves as an absent one.</summary>
    public bool HasFill => Fill is not OptionsFill.Literal || LiteralFillChar is not null;

    /// <summary>⛔ THE ONE §2023:11.9.10.4 section predicate for a record ROOT: GR2/GR3/GR4 route
    /// LOCAL-STORAGE / SCREEN / WORKING-STORAGE separately and GR1 folds ALL into all three; GR7 — "External items in
    /// the Working-storage section are not initialized when runtime elements are put into the initial state, except
    /// for those with the CONSTANT RECORD clause" — excludes an EXTERNAL root. Asked by the bind-time storage
    /// decision (<c>StorageFormPass</c>, which gives a fillable numeric item image storage) and by the codegen seed
    /// (<c>InitialStateBackground</c>), so the two cannot disagree about which items the background reaches.
    /// Section MEMBERSHIP is the caller's (root membership in the binder's own section lists, never "not a file
    /// record": §2023:13.18.63.4 GR2/GR3 put the file and linkage sections outside this rule's reach).</summary>
    public bool Governs(DataItem root, bool workingStorageRoot, bool localStorageRoot) =>
        ((Sections.HasFlag(OptionsSections.WorkingStorage) && workingStorageRoot)
         || (Sections.HasFlag(OptionsSections.LocalStorage) && localStorageRoot))
        && !(root.IsDescribedExternal && !root.IsConstantRecord);
}

/// <summary>The sections an INITIALIZE OPTIONS clause targets (a flags set; ALL ⇒ all three).</summary>
[Flags]
public enum OptionsSections { None = 0, LocalStorage = 1, Screen = 2, WorkingStorage = 4, All = LocalStorage | Screen | WorkingStorage }

/// <summary>The fill character of an INITIALIZE OPTIONS clause (§2023:11.9.10.4 GR5).</summary>
public enum OptionsFill { BinaryZeroes, HighValues, LowValues, Spaces, Literal }
