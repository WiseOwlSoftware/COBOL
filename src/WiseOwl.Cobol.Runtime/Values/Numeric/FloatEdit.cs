// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Text;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The FLOATING-POINT NUMERIC-EDITED form (ISO/IEC 1989:2023 §2023:13.18.40.4 GR13 b — a PICTURE whose two parts are
/// separated by the symbol <c>E</c>: a significand that is a numeric or fixed numeric-edited string with no
/// floating insertion and no zero suppression, and an exponent <c>+9</c>…<c>+9999</c>) — data-model design D21.
/// The item's storage is its character image (category numeric-edited, class alphanumeric); its
/// VALUE channel is EXACT DECIMAL: a store normalizes the sending value by integer arithmetic so the significand's
/// most significant digit is nonzero (§2023:14.6.8.4 GR1) and edits it into the mask (Table 7: simple, special and
/// fixed insertion for the significand, none for the exponent; rule 8 for zero), and a de-editing read
/// (§2023:14.9.25.4 GR5) yields a <see cref="CobolDec"/> — a significand and its own power of ten — never a
/// <c>double</c> (a 36-digit significand, §2023:13.18.40.3 SR15, does not round-trip binary64).
/// </summary>
public static class FloatEdit
{
    /// <summary>The parsed two-part structure of a floating-point numeric-edited PICTURE (dot-canonical: a
    /// DECIMAL-POINT IS COMMA mask is swapped on the way in and its image swapped back on the way out).</summary>
    /// <param name="SigPattern">The significand's expanded character-string, sign symbol included, in dot-canonical form.</param>
    /// <param name="SigDigits">The '9' positions of the significand (§2023:13.18.40.3 SR15: 1..36).</param>
    /// <param name="SigScale">The '9' positions right of the significand's '.' (0 when there is none).</param>
    /// <param name="SigSign">The significand's fixed-insertion sign symbol ('+', '-') or '\0' when unsigned.</param>
    /// <param name="ExpDigits">The '9' positions of the exponent (§2023:13.18.40.4 GR13 b: 1..4).</param>
    /// <param name="Edits">The item's PICTURE EDITING rules — only the IS form can reach this form (§2023:13.18.40.3
    /// SR12 bars the FOR form's extended editing sign control symbols from a floating-point edited item), and an
    /// IS-form character-1 is a SIMPLE INSERTION symbol (§2023:13.18.40.5 GR3), which Table 7 admits in the
    /// significand. In comma mode the literals are held PRE-SWAPPED, so the whole-image separator swap on the way
    /// out restores them (§2023:13.18.40.3 SR13 exchanges the SYMBOLS' roles, never a literal's characters).
    ///Null when the clause has no EDITING phrase.</param>
    public readonly record struct FloatMask(string SigPattern, int SigDigits, int SigScale, char SigSign, int ExpDigits,
        CobolEdit.EditRule[]? Edits = null)
    {
        /// <summary>The largest exponent magnitude the mask can hold (10^ExpDigits − 1).</summary>
        public int MaxExp => Pow10Int(ExpDigits) - 1;

        /// <summary>The whole item's character length: the significand's positions (each IS-form character-1
        /// counted at its literal-1's width — §2023:13.18.40.4 GR14 'es', "the size of literal-1 is counted in the size
        /// of the item") + 'E' + the exponent's sign + digits.</summary>
        public int Length
        {
            get
            {
                int n = 0;
                foreach (char c in SigPattern) n += CobolEdit.RuleFor(c, Edits) is { } r ? r.Width : 1;
                return n + 1 + 1 + ExpDigits;
            }
        }

        /// <summary>Parse an EXPANDED floating-point numeric-edited picture (repeats unrolled, uppercased — the
        /// analyzer's <c>EditMask</c>). The analyzer has already validated the form (§2023:13.18.40.4 GR13 b, Table 10 row
        /// E); this reads the structure it guaranteed.</summary>
        public static FloatMask Parse(string picture, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
        {
            if (commaMode)
            {
                picture = CobolEdit.SwapSeparators(picture);
                if (edits is not null)
                    edits = Array.ConvertAll(edits, r => r with { Neg = CobolEdit.SwapSeparators(r.Neg), Pos = CobolEdit.SwapSeparators(r.Pos) });
            }
            int e = picture.IndexOf('E');
            if (e < 0) throw new ArgumentException($"not a floating-point numeric-edited picture: {picture}", nameof(picture));
            string sig = picture[..e];
            string exp = picture[(e + 1)..];
            char sign = sig.Length > 0 && sig[0] is '+' or '-' ? sig[0] : '\0';
            int digits = 0, scale = 0; bool afterPoint = false;
            foreach (char c in sig)
            {
                if (c == '9') { digits++; if (afterPoint) scale++; }
                else if (c == '.') afterPoint = true;
            }
            int expDigits = exp.Count(c => c == '9');
            return new FloatMask(sig, digits, scale, sign, expDigits, edits is { Length: > 0 } ? edits : null);
        }
    }

    /// <summary>The disposition of a floating-point edited store — the caller (MOVE vs arithmetic) decides what
    /// each means (§2023:14.9.25.4 GR6 item 4 vs §2023:14.7.5 cases 3/4). <see cref="Inexact"/> is §2023:14.7.4.3 GR7's own
    /// outcome, reported only for <see cref="CobolRounding.Prohibited"/>: the significand cannot
    /// be represented exactly in the mask's digits, which is a size error and not a rounding.</summary>
    public enum FloatStoreOutcome { Ok, Overflow, Underflow, Inexact }

    /// <summary>The MOVE store (ISO §2023:14.9.25.4 GR6 item 4): a value farther from zero than the mask permits sets
    /// EC-DATA-OVERFLOW (fatal when the statement has it enabled) and — the content being "undefined" — stores the
    /// PINNED saturated image (all-nines significand at the maximum exponent, the value's sign; docs/CONFORMANCE.md);
    /// a value nearer to zero than the smallest nonzero the mask can hold "is treated as zero" — the rule-8 zero image,
    /// no exception. <paramref name="value"/> × 10^−<paramref name="valueScale"/> is the sending value.
    /// <para>⛔ <paramref name="mode"/> is the LANDING's, named by the caller: a MOVE passes
    /// <see cref="CobolRounding.Truncation"/> (§2023:14.6.8.4 GR2 aligns and truncates), and the no-phrase
    /// ARITHMETIC store passes the receiver's own §2023:14.7.4.3 mode — ROUNDED applies to a floating-point edited
    /// resultant exactly as to any other, at the significand's digit count; a PROHIBITED value the significand cannot
    /// hold exactly raises <see cref="CobolSizeError.ProhibitedInexact"/> here (§2023:14.7.4.3 GR7), where
    /// <see cref="TryFormatFloat(Int128, int, string, out string, CobolRounding, bool, bool, bool, CobolEdit.EditRule[])"/> answers false.</para></summary>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(Int128 value, int valueScale, string picture, CobolRounding mode, bool blankWhenZero = false, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
        => FormatFloatStoreCore((BigInteger)value, -valueScale, picture, mode, blankWhenZero, commaMode, edits);

    /// <summary>The unsigned-wide lane of <see cref="FormatFloatStore(Int128, int, string, CobolRounding, bool, bool, CobolEdit.EditRule[])"/>
    /// (kb/Work R10's <see cref="UInt128"/> carrier, a 16-byte unsigned COMP-5 item's full container value), through
    /// <see cref="UnsignedWideSignificand"/>. ⛔ Distinctly named, never an overload: an <c>int</c> constant converts
    /// implicitly to both wide types (<c>FixedPointStore.StoreUOrRaise</c>).</summary>
    [GeneratedCodeCallable]
    public static string FormatFloatStoreU(UInt128 value, int valueScale, string picture, CobolRounding mode, bool blankWhenZero = false, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
    {
        var (sig, scale) = UnsignedWideSignificand(value, valueScale);
        return FormatFloatStore(sig, scale, picture, mode, blankWhenZero, commaMode, edits);
    }

    /// <summary>An unsigned-wide value as the <see cref="Int128"/> significand the fixed lane takes: exact when it fits;
    /// past <see cref="Int128.MaxValue"/> (only a 39-digit container value) one decimal digit is folded
    /// ROUND-TO-ODD: the 38-digit quotient keeps an ODD last digit whenever the dropped digit is nonzero. A floating-point
    /// edited significand has far fewer than 37 digits, so every §2023:14.7.4.3 mode, and PROHIBITED's exactness test
    /// (rule 7), rounds the folded value exactly as it would the exact one: the same lowering argument the
    /// standard-decimal intermediate's round-to-odd rests on (docs/CONFORMANCE.md DOC-A.1-123).</summary>
    private static (Int128 Sig, int Scale) UnsignedWideSignificand(UInt128 value, int valueScale)
    {
        if (value <= (UInt128)Int128.MaxValue) return ((Int128)value, valueScale);
        UInt128 q = value / 10;
        if (value % 10 != 0 && q % 2 == 0) q++;
        return ((Int128)q, valueScale - 1);
    }

    /// <summary>The store of a <see cref="CobolDec"/>-carried sender (a standard-decimal intermediate or another
    /// floating-point edited item's de-edited value).</summary>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(CobolDec value, string picture, CobolRounding mode, bool blankWhenZero = false, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
        => FormatFloatStoreCore((BigInteger)value.Sig, value.Exp, picture, mode, blankWhenZero, commaMode, edits);

    /// <summary>The store of a binary64 sender - through its EXACT value (<see cref="CobolDec.FromBinary64ToOdd"/>), the manner every float-to-fixed landing uses: the receiver's mask rounds the value, so ROUNDED MODE IS PROHIBITED sees 0.1 as the inexact value it is.</summary>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(double value, string picture, CobolRounding mode, bool blankWhenZero = false, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
        => FormatFloatStore(CobolDec.FromBinary64ToOdd(value), picture, mode, blankWhenZero, commaMode, edits);

    /// <summary>An exact value of any width (<see cref="CobolExact"/>: a product past the Int128 carrier, a sum with a floating-point literal of a far exponent) from every
    /// digit: a significand of 33 to 36 digits (§2023:13.18.40.3 SR15) is not two digits coarser than the SDIDI's 34, so the value's 34-digit image would
    /// round it twice. A NaN or an infinity has no exact form and is edited as the binary64 it is.</summary>
    [GeneratedCodeCallable]
    public static string FormatFloatStoreExact(CobolExact value, string picture, CobolRounding mode, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
    {
        if (value.IsNonFinite(out double binary64)) return FormatFloatStore(binary64, picture, mode, blankWhenZero, commaMode, edits);
        if (value.IsNaN) return FormatFloatStore(value.Image, picture, mode, blankWhenZero, commaMode, edits);
        var exact = value.EveryDigit;
        return FormatFloatStoreCore(exact.Value, -exact.Scale, picture, mode, blankWhenZero, commaMode, edits);
    }

    private static string FormatFloatStoreCore(BigInteger sig, int exp10, string picture, CobolRounding mode, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
    {
        var m = FloatMask.Parse(picture, commaMode, edits);
        string image = FormatFloatCore(NormalizeFloat(sig, exp10, m, mode), m, blankWhenZero, out var outcome);
        // §2023:14.7.4.3 GR7 holds whether or not checking is enabled: a PROHIBITED value the significand cannot hold
        // exactly is never stored (a truncated landing would be wrong), one farther from zero than the picture permits included.
        if (outcome == FloatStoreOutcome.Inexact || (outcome == FloatStoreOutcome.Overflow && mode == CobolRounding.Prohibited)) throw CobolSizeError.ProhibitedInexact();
        if (outcome == FloatStoreOutcome.Overflow)
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataOverflow, $"the value {sig}E{exp10} is farther from zero than the picture {picture} permits");
        return commaMode ? CobolEdit.SwapSeparators(image) : image;
    }

    /// <summary>The ARITHMETIC store (ISO §2023:14.7.5 cases 3 and 4, receiver unchanged):
    /// false when the value is farther from zero than the mask permits, or nearer to zero where the statement's edition makes that
    /// a size error (<paramref name="underflowIsSizeError"/>, the compiler's <c>FloatUnderflow</c>; otherwise the zero image), or when
    /// <paramref name="mode"/> is <see cref="CobolRounding.Prohibited"/> and the significand cannot be represented
    /// exactly (§2023:14.7.4.3 GR7: the size error condition exists and the resultant is unchanged) — the caller
    /// raises the size error and leaves the receiver alone — else the edited image in <paramref name="image"/>,
    /// the significand rounded to the mask's digits by <paramref name="mode"/> (§2023:14.7.4.3 rules 3 to 10).</summary>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(Int128 value, int valueScale, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
        => TryFormatFloatCore((BigInteger)value, -valueScale, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);

    /// <summary>The unsigned-wide lane of <see cref="TryFormatFloat(Int128, int, string, out string, CobolRounding, bool, bool, bool, CobolEdit.EditRule[])"/>
    /// (distinctly named — see <see cref="FormatFloatStoreU"/>).</summary>
    [GeneratedCodeCallable]
    public static bool TryFormatFloatU(UInt128 value, int valueScale, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
    {
        var (sig, scale) = UnsignedWideSignificand(value, valueScale);
        return TryFormatFloat(sig, scale, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);
    }

    /// <inheritdoc cref="TryFormatFloat(Int128, int, string, out string, CobolRounding, bool, bool, bool, CobolEdit.EditRule[])"/>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(CobolDec value, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
        => TryFormatFloatCore((BigInteger)value.Sig, value.Exp, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);

    /// <inheritdoc cref="TryFormatFloat(Int128, int, string, out string, CobolRounding, bool, bool, bool, CobolEdit.EditRule[])"/>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(double value, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
        => TryFormatFloat(CobolDec.FromBinary64ToOdd(value), picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);

    /// <summary>The checked twin of <see cref="FormatFloatStoreExact(CobolExact, string, CobolRounding, bool, bool, CobolEdit.EditRule[])"/>.</summary>
    [GeneratedCodeCallable]
    public static bool TryFormatFloatExact(CobolExact value, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
    {
        if (value.IsNonFinite(out double binary64)) return TryFormatFloat(binary64, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);
        if (value.IsNaN) return TryFormatFloat(value.Image, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);
        var exact = value.EveryDigit;
        return TryFormatFloatCore(exact.Value, -exact.Scale, picture, out image, mode, underflowIsSizeError, blankWhenZero, commaMode, edits);
    }

    private static bool TryFormatFloatCore(BigInteger sig, int exp10, string picture, out string image, CobolRounding mode, bool underflowIsSizeError, bool blankWhenZero, bool commaMode, CobolEdit.EditRule[]? edits)
    {
        var m = FloatMask.Parse(picture, commaMode, edits);
        string img = FormatFloatCore(NormalizeFloat(sig, exp10, m, mode), m, blankWhenZero, out var outcome);
        image = commaMode ? CobolEdit.SwapSeparators(img) : img;
        return outcome == FloatStoreOutcome.Ok || (outcome == FloatStoreOutcome.Underflow && !underflowIsSizeError);
    }

    /// <summary>The core: normalize (§2023:14.6.8.4 GR1) by exact integer arithmetic to the mask's significand digit
    /// count, round the dropped digits by <paramref name="mode"/> through the ONE rounding kernel
    /// (<see cref="CobolNum.RoundDiv{T}"/>), decide the outcome against the exponent's capacity, render
    /// (§2023:13.18.40.5 Table 7 + rule 8).
    /// <para>⛔ THE ROUNDING PRECEDES THE RANGE TEST. §2023:14.7.5 case 3 is "after radix point
    /// alignment and any applicable rounding specifications", so a significand that rounds up past its last digit
    /// (<c>9.995</c> into <c>+9.99E+99</c> is <c>+1.00E+01</c>) is renormalized and its exponent re-checked against
    /// the mask's capacity, and a value just under the underflow bound that rounds up to the smallest
    /// representable nonzero is that value and not a size error. A MOVE passes TRUNCATION (§2023:14.6.8.4 GR2) and
    /// never carries.</para></summary>
    private static string FormatFloatCore(in NormalizedFloat n, in FloatMask m, bool blankWhenZero, out FloatStoreOutcome outcome)
    {
        outcome = n.Outcome;
        // BLANK WHEN ZERO (§2023:13.18.8.4 GR1) tests THE VALUE BEING STORED, here and at the underflow arm of
        // NormalizeFloat — the only two ways this form stores zero, since normalization leaves the significand's
        // leading digit nonzero and its truncation therefore cannot produce a zero. Otherwise
        // rule 8's zero image: all significand and exponent digits zero, both signs positive.
        if (n.Zero)
            return blankWhenZero ? new string(' ', m.Length) : RenderFloat(m, negative: false, new string('0', m.SigDigits), 0);
        return RenderFloat(m, n.Negative, n.Significand.ToString(System.Globalization.CultureInfo.InvariantCulture).PadLeft(m.SigDigits, '0'), n.Exponent);
    }

    /// <summary>A value as the floating-point numeric-edited item holds it: the sign, the <c>SigDigits</c>-digit
    /// significand and the exponent that keeps the value, or zero (<see cref="Zero"/>). On overflow it is the pinned
    /// saturated image's content (all nines at the maximum exponent); on underflow it is zero (§2023:14.9.25.4 GR6d 4 b).</summary>
    private readonly record struct NormalizedFloat(bool Zero, bool Negative, Int128 Significand, int Exponent,
        FloatStoreOutcome Outcome);

    /// <summary>⛔ THE ONE NORMALIZATION OF A VALUE INTO A FLOATING-POINT EDITED ITEM'S SHAPE (§2023:14.6.8.4 GR1), shared by
    /// the store (<see cref="FormatFloatCore"/>) and by <see cref="TruncateToFloatShape"/>, which asks what the item
    /// WOULD hold for a value without writing an image. Rounds the dropped digits by
    /// <paramref name="mode"/>, then decides the outcome against the exponent's capacity.</summary>
    private static NormalizedFloat NormalizeFloat(BigInteger sig, int exp10, in FloatMask m, CobolRounding mode)
    {
        if (sig.IsZero) return new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Ok);
        bool negative = sig.Sign < 0, inexact = false;
        BigInteger a = BigInteger.Abs(sig);
        int d = DigitCount(a);
        // S = a × 10^k with exactly SigDigits digits (leading digit nonzero by construction; dropped digits round
        // by `mode` — TRUNCATION for a MOVE, §2023:14.6.8.4 GR2 → §2023:13.18.40's alignment / truncation rules); the
        // exponent that keeps the value:
        // value = a × 10^exp10 = (S × 10^−SigScale) × 10^E  ⇒  E = d + exp10 + SigScale − SigDigits.
        int k = m.SigDigits - d;
        int e = d + exp10 + m.SigScale - m.SigDigits;
        var tenK = BigInteger.Pow(10, Math.Abs(k));
        // k < 0 drops digits: the SIGNED value goes to the kernel, because TOWARD-GREATER and TOWARD-LESSER depend
        // on the sign and the kernel takes the away-from-zero step from it (§2023:14.7.4.3 rules 3, 8 and 9).
        // §2023:14.7.4.3 GR7: PROHIBITED and a nonzero dropped tail is the Inexact OUTCOME, never a rounding — so the kernel,
        // which raises for PROHIBITED, is asked for the truncation the outcome's image carries, and each
        // caller acts on the outcome (the Try form answers false, the unchecked store raises).
        inexact = k < 0 && mode == CobolRounding.Prohibited && !(a % tenK).IsZero;
        var s = k >= 0 ? a * tenK
            : BigInteger.Abs(CobolNum.RoundDiv(sig, tenK, mode == CobolRounding.Prohibited ? CobolRounding.Truncation : mode));
        if (k < 0)
        {
            if (DigitCount(s) > m.SigDigits)     // rounded up past the last digit: 9.99|5 → 10.00
            {
                s /= 10;
                e++;
            }
        }
        int maxExp = m.MaxExp;
        if (e > maxExp)   // the pinned saturated image
            return new NormalizedFloat(false, negative, Pow10.AsWide(m.SigDigits) - 1, maxExp, FloatStoreOutcome.Overflow);
        if (e < -maxExp) return NearestTheBottom(a.ToString(System.Globalization.CultureInfo.InvariantCulture), exp10, negative, m, mode);
        return new NormalizedFloat(false, negative, (Int128)s, e, inexact ? FloatStoreOutcome.Inexact : FloatStoreOutcome.Ok);
    }

    /// <summary>A nonzero magnitude, its <paramref name="digits"/> × 10^<paramref name="exp10"/>, below the item's smallest nonzero one, 1 at the lowest exponent:
    /// the mode chooses between the two values around it, zero and that one ("rounded to the nearest value that can be represented in the
    /// resultant identifier", §2023:14.7.4.3 GR4, and its siblings). A value the mode rounds to zero is the underflow, and it is zero that is
    /// stored (§2023:14.9.25.4 GR6d 4 b, "is treated as zero"; a MOVE truncates), so §2023:13.18.8.4 GR1 blanks. Under PROHIBITED neither is the
    /// value's exact representation (GR7).</summary>
    private static NormalizedFloat NearestTheBottom(string digits, int exp10, bool negative, in FloatMask m, CobolRounding mode)
    {
        if (mode == CobolRounding.Prohibited) return new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Inexact);
        // The smallest nonzero value is 10^bottom, and half of it is 5 at the next lower position: a value whose leading digit stands below that
        // position is under the half, and one whose leading digit stands at it compares with it as its digits do with "5".
        int bottom = m.SigDigits - 1 - m.SigScale - m.MaxExp;
        int againstHalf = digits.Length - 1 + exp10 < bottom - 1 ? -1 : string.CompareOrdinal(digits.TrimEnd('0'), "5");
        return RoundingRule.Bumps(RoundingRule.StepOf(mode, negative), truncatedIsOdd: false, againstHalf)
            ? new NormalizedFloat(false, negative, Pow10.AsWide(m.SigDigits - 1), -m.MaxExp, FloatStoreOutcome.Ok)
            : new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Underflow);
    }

    /// <summary>⛔ §2014:14.7.3.2 GR11a — under standard-decimal arithmetic, "If the rounding specification would result in a value that is
    /// farther from zero than is allowed for an SBIDI or SDIDI respectively, the EC-SIZE-OVERFLOW exception condition is set to exist, the
    /// size error condition exists, and the content of the resultant identifier is unchanged." The SDIDI's largest value has 34 nines, so
    /// a value the significand's fewer digits round up can pass it, and an item whose exponent has four digits would hold the result. The
    /// value itself when the rounding stays within the SDIDI, and when another condition is the store's outcome ("no other exception
    /// condition has been raised in the rounding process"). The rule is COBOL-2014's alone (VCR row 7.151).</summary>
    [GeneratedCodeCallable]
    public static CobolDec RoundWithinSdidi(CobolDec value, string picture, CobolRounding mode, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
    {
        var m = FloatMask.Parse(picture, commaMode, edits);
        var n = NormalizeFloat(value.Sig, value.Exp, m, mode);
        return n is { Zero: false, Outcome: FloatStoreOutcome.Ok } && n.Exponent - m.SigScale + m.SigDigits - 1 > CobolDec.MaxAdjustedExp
            ? throw CobolSizeError.RoundedPastSdidi()
            : value;
    }

    /// <summary>⛔ THE VALUE A FLOATING-POINT NUMERIC-EDITED ITEM HOLDS FOR <paramref name="value"/> UNDER TRUNCATION — the
    /// shape ISO §2023:14.9.12.4 GR6c asks of the subsidiary quotient of <c>DIVIDE ... GIVING identifier-3 REMAINDER</c> when
    /// identifier-3 is such an item: "derived from the quotient by truncation of digits at the least
    /// significant end and that has the same number of digits and the same decimal point location as the data item
    /// referenced by identifier-3". A floating-point item has no fixed decimal point location, only a significand of
    /// <c>SigDigits</c> digits normalized so that its leading digit is nonzero (§2023:14.6.8.4 GR1), so the quotient keeps its own
    /// leading <c>SigDigits</c> digits at its own exponent: +9.99E+99 holds 1/3000 as 3.33E-04, not as the 0.00 a fixed
    /// scale would leave. It is <see cref="FormatFloatStore(CobolDec, string, CobolRounding, bool, bool, CobolEdit.EditRule[])"/>'s
    /// own normalization (<see cref="NormalizeFloat"/>) with the image left unwritten, so the subsidiary quotient and the
    /// stored one cannot disagree about the item's shape: a value past the exponent's range is the pinned saturated
    /// content and one nearer to zero than the item can hold is zero, exactly as the store leaves them.</summary>
    [GeneratedCodeCallable]
    public static CobolDec TruncateToFloatShape(CobolDec value, string picture, bool commaMode = false, CobolEdit.EditRule[]? edits = null)
    {
        var m = FloatMask.Parse(picture, commaMode, edits);
        var n = NormalizeFloat(value.Sig, value.Exp, m, CobolRounding.Truncation);
        if (n.Zero) return new CobolDec(0, 0);
        // The mask's own SigScale is the significand's decimal point location: value = ±S × 10^(E − SigScale).
        return new CobolDec(n.Negative ? -n.Significand : n.Significand, n.Exponent - m.SigScale);
    }

    /// <summary>Render a normalized significand digit string and exponent into the mask (dot-canonical).</summary>
    private static string RenderFloat(in FloatMask m, bool negative, string sigDigits, int e)
    {
        var sb = new StringBuilder(m.Length);
        int next = 0;
        foreach (char c in m.SigPattern)
        {
            switch (c)
            {
                case '9': sb.Append(sigDigits[next++]); break;
                case '+': sb.Append(negative ? '-' : '+'); break;   // Table 8 fixed insertion
                case '-': sb.Append(negative ? '-' : ' '); break;
                // SIMPLE INSERTION from the ONE set (§2023:13.18.40.5 GR3, Table 7's "Simple insertion … for the
                // significand part") — 'B' inserts a space, '0' '/' ',' insert themselves, and an IS-form PICTURE
                // EDITING character-1 inserts its WHOLE literal-1 (rule 3: "if literal-1 is specified, character-1"
                // is a simple insertion symbol; GR14 'es' counts literal-1's size). The FOR form
                // never reaches here: §2023:13.18.40.3 SR12 bars extended editing sign control symbols from this form
                // (FloatEditedPicture.AnalyzeFloatEdited, COBOL1658). '.' is SPECIAL insertion (rule 4) and falls to
                // the default, which copies every remaining mask character verbatim.
                default:
                    if (CobolEdit.RuleFor(c, m.Edits) is { SimpleInsertion: true } r) sb.Append(r.Pos);
                    else sb.Append(CobolEdit.TrySimpleInsertion(c, null, out char ins) ? ins : c);
                    break;
            }
        }
        sb.Append('E');
        sb.Append(e < 0 ? '-' : '+');
        sb.Append(Math.Abs(e).ToString().PadLeft(m.ExpDigits, '0'));
        return sb.ToString();
    }

    /// <summary>DE-EDIT a floating-point numeric-edited image (ISO §2023:14.9.25.4 GR5): the significand's digit positions
    /// and sign, the 'E', the exponent's sign and digits, back to the exact value <c>±S × 10^(E − SigScale)</c>.
    /// An ALL-SPACES image of an item with BLANK WHEN ZERO (<paramref name="blankWhenZero"/>) is that item's zero
    /// (§2023:13.18.8.4 GR3: the sending data item's "value … is considered to be zero"). Under EC-DATA-INCOMPATIBLE
    /// checking (§2023:14.6.13.2 GR4: content "not a possible result for any editing operation in that data item"),
    /// the image is verified to be an editing result by the fixed-point form's own test — <see cref="FormatFloatCore"/>
    /// of the de-edited value, with the item's BLANK WHEN ZERO, must reproduce it, so a significand that §2023:14.6.8.4 GR1
    /// would have normalized (a leading zero on a nonzero value), a nonzero exponent on a zero value and every
    /// misplaced character are one and the same mismatch — and the fatal exception is raised before any receiver is
    /// written. With checking off a non-digit contributes zero (the tolerant direction the zoned/packed decoders take).</summary>
    [GeneratedCodeCallable]
    public static CobolDec DeEditFloat(string image, string picture, bool commaMode = false, CobolEdit.EditRule[]? edits = null,
        bool blankWhenZero = false)
    {
        CobolDec value = DeEditFloatCore(image, picture, commaMode, edits, blankWhenZero, verify: ExceptionState.IsChecked(CheckedCondition.DataIncompatible),
            out string? incompatible);
        if (incompatible is not null) ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible, incompatible);
        return value;
    }

    /// <summary>Whether a floating-point numeric-edited item's content is one its PICTURE admits (ISO §2023:13.18.40.4 GR15, the format validation
    /// stage of a VALIDATE statement): a possible result of editing into the picture, the test <see cref="DeEditFloat"/> makes under
    /// EC-DATA-INCOMPATIBLE checking (§2023:14.6.13.2 GR4), raising nothing.</summary>
    [GeneratedCodeCallable]
    public static bool FloatConformsToPicture(string image, string picture, bool commaMode = false, CobolEdit.EditRule[]? edits = null, bool blankWhenZero = false)
    {
        DeEditFloatCore(image, picture, commaMode, edits, blankWhenZero, verify: true, out string? incompatible);
        return incompatible is null;
    }

    /// <summary>The de-editing walk of <see cref="DeEditFloat"/>; with <paramref name="verify"/>, <paramref name="incompatible"/> names a content
    /// that is not a possible editing result (null otherwise), and nothing is raised here.</summary>
    private static CobolDec DeEditFloatCore(string image, string picture, bool commaMode, CobolEdit.EditRule[]? edits, bool blankWhenZero, bool verify,
        out string? incompatible)
    {
        incompatible = null;
        var m = FloatMask.Parse(picture, commaMode, edits);
        if (blankWhenZero && CobolEdit.IsBlanked(image)) return new CobolDec(0, 0);   // §2023:13.18.8.4 GR3
        if (commaMode) image = CobolEdit.SwapSeparators(image);
        bool negative = false;
        BigInteger s = BigInteger.Zero;
        int i = 0;
        char At() => i < image.Length ? image[i] : (char)0;
        foreach (char c in m.SigPattern)
        {
            // An IS-form character-1 stands for its whole literal-1 (GR14 'es'): it holds no digit and no sign.
            if (CobolEdit.RuleFor(c, m.Edits) is { SimpleInsertion: true } r)
            {
                i += r.Width;
                continue;
            }
            char ch = At(); i++;
            switch (c)
            {
                case '9': s = s * 10 + (char.IsAsciiDigit(ch) ? ch - '0' : 0); break;   // a non-digit contributes zero at its position
                case '+' or '-': if (ch == '-') negative = true; break;
            }
        }
        i++;   // the 'E'
        bool expNeg = At() == '-'; i++;
        int e = 0;
        for (int k = 0; k < m.ExpDigits; k++)
        {
            char ch = At(); i++;
            if (char.IsAsciiDigit(ch)) e = e * 10 + (ch - '0');
        }
        if (expNeg) e = -e;
        if (verify)
        {
            // The image's own digits fit the mask, so the round trip drops none and the mode is moot.
            string expected = FormatFloatCore(NormalizeFloat(negative ? -s : s, e - m.SigScale, m, CobolRounding.Truncation), m, blankWhenZero, out _);
            if (expected != image)
                incompatible = $"the content '{image}' is not a possible result of editing into {picture} (a de-editing MOVE, ISO §2023:14.6.13.2 GR4)";
        }
        // The significand's digits fit Int128 (≤ 36 digits, SR15).
        Int128 sig = (Int128)s;
        return new CobolDec(negative ? -sig : sig, e - m.SigScale);
    }

    private static int DigitCount(BigInteger a) => a.IsZero ? 1 : a.ToString().Length;

    private static int Pow10Int(int n) { int r = 1; for (int i = 0; i < n; i++) r *= 10; return r; }
}
