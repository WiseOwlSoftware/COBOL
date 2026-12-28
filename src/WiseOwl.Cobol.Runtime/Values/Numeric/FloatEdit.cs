// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The floating-point numeric-edited form (ISO/IEC 1989:2023 §2023:13.18.40.4 GR13 b, a PICTURE whose two parts are
/// separated by the symbol <c>E</c>: a significand that is a numeric or fixed numeric-edited string with no
/// floating insertion and no zero suppression, and an exponent <c>+9</c>…<c>+9999</c>).
/// The item's storage is its character image (category numeric-edited, class alphanumeric); its
/// value is exact decimal: a store normalizes the sending value by integer arithmetic so the significand's
/// most significant digit is nonzero (§2023:14.6.8.4 GR1) and edits it into the mask (Table 7: simple, special and
/// fixed insertion for the significand, none for the exponent; rule 8 for zero), and a de-editing read
/// (§2023:14.9.25.4 GR5) yields a <see cref="CobolDec"/> (a significand and its own power of ten) never a
/// <c>double</c> (a 36-digit significand, §2023:13.18.40.3 SR15, does not round-trip binary64).
/// </summary>
public static class FloatEdit
{
    /// <summary>The two-part structure of a floating-point numeric-edited PICTURE, analyzed once: a generated module declares one per distinct mask, a
    /// <c>static readonly</c> field of its <c>__EditMasks</c> class, and every entry of <see cref="FloatEdit"/> takes it (dot-canonical: a
    /// DECIMAL-POINT IS COMMA mask is swapped on the way in and its image swapped back on the way out).</summary>
    public sealed class FloatMask
    {
        /// <summary>Analyze an expanded floating-point numeric-edited picture (repeats unrolled, uppercased, the
        /// analyzer's <c>PicInfo.EditMask</c> string). The analyzer has already validated the form (§2023:13.18.40.4 GR13 b, Table 10 row
        /// E); this reads the structure it guaranteed.</summary>
        /// <param name="picture">The expanded picture, as the program writes it.</param>
        /// <param name="edits">The item's PICTURE EDITING rules, or null for an item with none.</param>
        /// <param name="blankWhenZero">Whether the item has BLANK WHEN ZERO (§2023:13.18.8.4 GR1).</param>
        /// <param name="commaMode">Whether the item is described under DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14).</param>
        [GeneratedCodeCallable]
        public FloatMask(string picture, CobolEdit.EditRule[]? edits = null, bool blankWhenZero = false, bool commaMode = false)
        {
            Picture = picture;
            BlankWhenZero = blankWhenZero;
            CommaMode = commaMode;
            if (commaMode)
            {
                picture = CobolEdit.SwapSeparators(picture);
                if (edits is not null)
                    edits = Array.ConvertAll(edits, r => r with { Neg = CobolEdit.SwapSeparators(r.Neg), Pos = CobolEdit.SwapSeparators(r.Pos) });
            }
            int e = picture.IndexOf('E');
            if (e < 0) throw new ArgumentException($"not a floating-point numeric-edited picture: {picture}", nameof(picture));
            SigPattern = picture[..e];
            SigSign = SigPattern.Length > 0 && SigPattern[0] is '+' or '-' ? SigPattern[0] : '\0';
            bool afterPoint = false;
            foreach (char c in SigPattern)
            {
                if (c == '9') { SigDigits++; if (afterPoint) SigScale++; }
                else if (c == '.') afterPoint = true;
            }
            ExpDigits = picture[(e + 1)..].Count(c => c == '9');
            Edits = edits is { Length: > 0 } ? edits : null;
            MaxExp = Pow10Int(ExpDigits) - 1;
            int significand = 0;
            foreach (char c in SigPattern) significand += CobolEdit.RuleFor(c, Edits) is { } r ? r.Width : 1;
            Length = significand + 1 + 1 + ExpDigits;
        }

        /// <summary>The picture as the program writes it.</summary>
        internal string Picture { get; }

        /// <summary>Whether the item has BLANK WHEN ZERO.</summary>
        internal bool BlankWhenZero { get; }

        /// <summary>Whether the item is described under DECIMAL-POINT IS COMMA.</summary>
        internal bool CommaMode { get; }

        /// <summary>The significand's expanded character-string, sign symbol included, in dot-canonical form.</summary>
        internal string SigPattern { get; }

        /// <summary>The '9' positions of the significand (§2023:13.18.40.3 SR15: 1..36).</summary>
        public int SigDigits { get; }

        /// <summary>The '9' positions right of the significand's '.' (0 when there is none).</summary>
        public int SigScale { get; }

        /// <summary>The significand's fixed-insertion sign symbol ('+', '-') or '\0' when unsigned.</summary>
        public char SigSign { get; }

        /// <summary>The '9' positions of the exponent (§2023:13.18.40.4 GR13 b: 1..4).</summary>
        public int ExpDigits { get; }

        /// <summary>The item's PICTURE EDITING rules, only the IS form can reach this form (§2023:13.18.40.3
        /// SR12 bars the FOR form's extended editing sign control symbols from a floating-point edited item), and an
        /// IS-form character-1 is a simple insertion symbol (§2023:13.18.40.5 GR3), which Table 7 admits in the
        /// significand. In comma mode the literals are held PRE-SWAPPED, so the whole-image separator swap on the way
        /// out restores them (§2023:13.18.40.3 SR13 exchanges the symbols' roles, never a literal's characters).
        /// Null when the clause has no EDITING phrase.</summary>
        internal CobolEdit.EditRule[]? Edits { get; }

        /// <summary>The largest exponent magnitude the mask can hold (10^ExpDigits − 1).</summary>
        public int MaxExp { get; }

        /// <summary>The whole item's character length: the significand's positions (each IS-form character-1
        /// counted at its literal-1's width, §2023:13.18.40.4 GR14 'es', "the size of literal-1 is counted in the size
        /// of the item") + 'E' + the exponent's sign + digits.</summary>
        internal int Length { get; }
    }

    /// <summary>The disposition of a floating-point edited store: the caller (MOVE vs arithmetic) decides what
    /// each means (§2023:14.9.25.4 GR6 item 4 vs §2023:14.7.5 cases 3/4). <see cref="Inexact"/> is §2023:14.7.4.3 GR7's own
    /// outcome, reported only for <see cref="CobolRounding.Prohibited"/>: the significand cannot
    /// be represented exactly in the mask's digits, which is a size error and not a rounding.</summary>
    public enum FloatStoreOutcome { Ok, Overflow, Underflow, Inexact }

    /// <summary>The MOVE store (ISO §2023:14.9.25.4 GR6 item 4): a value farther from zero than the mask permits sets
    /// EC-DATA-OVERFLOW (fatal when the statement has it enabled) and, the content being "undefined", stores the
    /// pinned saturated image (all-nines significand at the maximum exponent, the value's sign; docs/conformance);
    /// a value nearer to zero than the smallest nonzero the mask can hold "is treated as zero", the rule-8 zero image,
    /// no exception. <paramref name="value"/> × 10^−<paramref name="valueScale"/> is the sending value.
    /// <para><paramref name="mode"/> is the landing's, named by the caller: a MOVE passes
    /// <see cref="CobolRounding.Truncation"/> (§2023:14.6.8.4 GR2 aligns and truncates), and the no-phrase
    /// arithmetic store passes the receiver's own §2023:14.7.4.3 mode, ROUNDED applies to a floating-point edited
    /// resultant exactly as to any other, at the significand's digit count; a PROHIBITED value the significand cannot
    /// hold exactly raises <see cref="CobolSizeError.ProhibitedInexact"/> here (§2023:14.7.4.3 GR7), where
    /// <see cref="TryFormatFloat(Int128, int, FloatMask, out string, CobolRounding, bool)"/> answers false.</para></summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(Int128 value, int valueScale, FloatMask mask, CobolRounding mode)
        => FormatFloatStoreCore((BigInteger)value, -valueScale, mask, mode);

    /// <summary>The unsigned-wide lane of <see cref="FormatFloatStore(Int128, int, FloatMask, CobolRounding)"/>
    /// (the <see cref="UInt128"/> carrier of a 16-byte unsigned COMP-5 item's full container value), through
    /// <see cref="UnsignedWideSignificand"/>. Distinctly named, never an overload: an <c>int</c> constant converts
    /// implicitly to both wide types (<c>FixedPointStore.StoreUOrRaise</c>).</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static string FormatFloatStoreU(UInt128 value, int valueScale, FloatMask mask, CobolRounding mode)
    {
        var (sig, scale) = UnsignedWideSignificand(value, valueScale);
        return FormatFloatStore(sig, scale, mask, mode);
    }

    /// <summary>An unsigned-wide value as the <see cref="Int128"/> significand the fixed lane takes: exact when it fits;
    /// past <see cref="Int128.MaxValue"/> (only a 39-digit container value) one decimal digit is folded
    /// round-to-odd: the 38-digit quotient keeps an odd last digit whenever the dropped digit is nonzero. A floating-point
    /// edited significand has at most 36 digits, at least two fewer than the 38 kept, so every §2023:14.7.4.3 mode, and PROHIBITED's exactness test
    /// (rule 7), rounds the folded value exactly as it would the exact one: the same lowering argument the
    /// standard-decimal intermediate's round-to-odd rests on (docs/conformance DOC-A.1-123).</summary>
    private static (Int128 Sig, int Scale) UnsignedWideSignificand(UInt128 value, int valueScale)
    {
        if (value <= (UInt128)Int128.MaxValue) return ((Int128)value, valueScale);
        UInt128 q = value / 10;
        if (value % 10 != 0 && q % 2 == 0) q++;
        return ((Int128)q, valueScale - 1);
    }

    /// <summary>The store of a <see cref="CobolDec"/>-carried sender (a standard-decimal intermediate or another
    /// floating-point edited item's de-edited value).</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(CobolDec value, FloatMask mask, CobolRounding mode)
        => FormatFloatStoreCore((BigInteger)value.Sig, value.Exp, mask, mode);

    /// <summary>The store of a binary64 sender - through its exact value (<see cref="CobolDec.FromBinary64ToOdd"/>), the manner every float-to-fixed landing uses: the receiver's mask rounds the value, so ROUNDED MODE IS PROHIBITED sees 0.1 as the inexact value it is.</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static string FormatFloatStore(double value, FloatMask mask, CobolRounding mode)
        => FormatFloatStore(CobolDec.FromBinary64ToOdd(value), mask, mode);

    /// <summary>An exact value of any width (<see cref="CobolExact"/>: a product past the Int128 carrier, a sum with a floating-point literal of a far exponent) from every
    /// digit: a significand of 33 to 36 digits (§2023:13.18.40.3 SR15) is not two digits coarser than the SDIDI's 34, so the value's 34-digit image would
    /// round it twice. A NaN or an infinity has no exact form and is edited as the binary64 it is.</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static string FormatFloatStoreExact(CobolExact value, FloatMask mask, CobolRounding mode)
    {
        if (value.IsNonFinite(out double binary64)) return FormatFloatStore(binary64, mask, mode);
        if (value.IsNaN) return FormatFloatStore(value.Image, mask, mode);
        var exact = value.ToSignificand(mask.SigDigits);
        return FormatFloatStoreCore(exact.Value, -exact.Scale, mask, mode);
    }

    private static string FormatFloatStoreCore(BigInteger sig, int exp10, FloatMask mask, CobolRounding mode)
    {
        string image = FormatFloatCore(NormalizeFloat(sig, exp10, mask, mode), mask, out var outcome);
        // §2023:14.7.4.3 GR7 holds whether or not checking is enabled: a PROHIBITED value the significand cannot hold
        // exactly is never stored (a truncated landing would be wrong), one farther from zero than the picture permits included.
        if (outcome == FloatStoreOutcome.Inexact || (outcome == FloatStoreOutcome.Overflow && mode == CobolRounding.Prohibited)) throw CobolSizeError.ProhibitedInexact();
        if (outcome == FloatStoreOutcome.Overflow)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataOverflow, $"the value {sig}E{exp10} is farther from zero than the picture {mask.Picture} permits");
        return mask.CommaMode ? CobolEdit.SwapSeparators(image) : image;
    }

    /// <summary>The arithmetic store (ISO §2023:14.7.5 cases 3 and 4, receiver unchanged):
    /// false when the value is farther from zero than the mask permits, or nearer to zero where the statement's edition makes that
    /// a size error (<paramref name="underflowIsSizeError"/>, the compiler's <c>FloatUnderflow</c>; otherwise the zero image), or when
    /// <paramref name="mode"/> is <see cref="CobolRounding.Prohibited"/> and the significand cannot be represented
    /// exactly (§2023:14.7.4.3 GR7: the size error condition exists and the resultant is unchanged) (the caller
    /// raises the size error and leaves the receiver alone) else the edited image in <paramref name="image"/>,
    /// the significand rounded to the mask's digits by <paramref name="mode"/> (§2023:14.7.4.3 rules 3 to 10).</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="image">The characters of the edited item; not to be stored when the answer is false.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(Int128 value, int valueScale, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
        => TryFormatFloatCore((BigInteger)value, -valueScale, mask, out image, mode, underflowIsSizeError);

    /// <summary>The unsigned-wide lane of <see cref="TryFormatFloat(Int128, int, FloatMask, out string, CobolRounding, bool)"/>
    /// (distinctly named, see <see cref="FormatFloatStoreU"/>).</summary>
    /// <param name="value">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="valueScale">The number of fraction digits of <paramref name="value"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="image">The characters of the edited item; not to be stored when the answer is false.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static bool TryFormatFloatU(UInt128 value, int valueScale, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
    {
        var (sig, scale) = UnsignedWideSignificand(value, valueScale);
        return TryFormatFloat(sig, scale, mask, out image, mode, underflowIsSizeError);
    }

    /// <inheritdoc cref="TryFormatFloat(Int128, int, FloatMask, out string, CobolRounding, bool)"/>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(CobolDec value, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
        => TryFormatFloatCore((BigInteger)value.Sig, value.Exp, mask, out image, mode, underflowIsSizeError);

    /// <inheritdoc cref="TryFormatFloat(Int128, int, FloatMask, out string, CobolRounding, bool)"/>
    [GeneratedCodeCallable]
    public static bool TryFormatFloat(double value, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
        => TryFormatFloat(CobolDec.FromBinary64ToOdd(value), mask, out image, mode, underflowIsSizeError);

    /// <summary>The checked twin of <see cref="FormatFloatStoreExact(CobolExact, FloatMask, CobolRounding)"/>.</summary>
    /// <param name="value">The value to store.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="image">The characters of the edited item; not to be stored when the answer is false.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static bool TryFormatFloatExact(CobolExact value, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
    {
        if (value.IsNonFinite(out double binary64)) return TryFormatFloat(binary64, mask, out image, mode, underflowIsSizeError);
        if (value.IsNaN) return TryFormatFloat(value.Image, mask, out image, mode, underflowIsSizeError);
        var exact = value.ToSignificand(mask.SigDigits);
        return TryFormatFloatCore(exact.Value, -exact.Scale, mask, out image, mode, underflowIsSizeError);
    }

    private static bool TryFormatFloatCore(BigInteger sig, int exp10, FloatMask mask, out string image, CobolRounding mode, bool underflowIsSizeError)
    {
        string img = FormatFloatCore(NormalizeFloat(sig, exp10, mask, mode), mask, out var outcome);
        image = mask.CommaMode ? CobolEdit.SwapSeparators(img) : img;
        return outcome == FloatStoreOutcome.Ok || (outcome == FloatStoreOutcome.Underflow && !underflowIsSizeError);
    }

    /// <summary>The core: normalize (§2023:14.6.8.4 GR1) by exact integer arithmetic to the mask's significand digit
    /// count, round the dropped digits by the statement's rounding mode through the one rounding kernel
    /// (<see cref="CobolNum.RoundDiv{T}"/>), decide the outcome against the exponent's capacity, render
    /// (§2023:13.18.40.5 Table 7 + rule 8).
    /// <para>The rounding precedes the range test. §2023:14.7.5 case 3 is "after radix point
    /// alignment and any applicable rounding specifications", so a significand that rounds up past its last digit
    /// (<c>9.995</c> into <c>+9.99E+99</c> is <c>+1.00E+01</c>) is renormalized and its exponent re-checked against
    /// the mask's capacity, and a value just under the underflow bound that rounds up to the smallest
    /// representable nonzero is that value and not a size error. A MOVE passes TRUNCATION (§2023:14.6.8.4 GR2) and
    /// never carries.</para></summary>
    private static string FormatFloatCore(in NormalizedFloat n, FloatMask mask, out FloatStoreOutcome outcome)
    {
        outcome = n.Outcome;
        // BLANK WHEN ZERO (§2023:13.18.8.4 GR1) tests the VALUE being stored, here and at the underflow arm of
        // NormalizeFloat: the only two ways this form stores zero, since normalization leaves the significand's
        // leading digit nonzero and its truncation therefore cannot produce a zero. Otherwise
        // rule 8's zero image: all significand and exponent digits zero, both signs positive.
        if (n.Zero)
            return mask.BlankWhenZero ? new string(' ', mask.Length) : RenderFloat(mask, negative: false, new string('0', mask.SigDigits), 0);
        return RenderFloat(mask, n.Negative, n.Significand.ToString(System.Globalization.CultureInfo.InvariantCulture).PadLeft(mask.SigDigits, '0'), n.Exponent);
    }

    /// <summary>A value as the floating-point numeric-edited item holds it: the sign, the <c>SigDigits</c>-digit
    /// significand and the exponent that keeps the value, or zero (<see cref="Zero"/>). On overflow it is the pinned
    /// saturated image's content (all nines at the maximum exponent); on underflow it is zero (§2023:14.9.25.4 GR6d 4 b).</summary>
    private readonly record struct NormalizedFloat(bool Zero, bool Negative, Int128 Significand, int Exponent,
        FloatStoreOutcome Outcome);

    /// <summary>The one normalization of a value into a floating-point edited item's shape (§2023:14.6.8.4 GR1), shared by
    /// the store (<see cref="FormatFloatCore"/>) and by <see cref="TruncateToFloatShape"/>, which asks what the item
    /// would hold for a value without writing an image. Rounds the dropped digits by
    /// <paramref name="mode"/>, then decides the outcome against the exponent's capacity.</summary>
    private static NormalizedFloat NormalizeFloat(BigInteger sig, int exp10, FloatMask mask, CobolRounding mode)
    {
        if (sig.IsZero) return new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Ok);
        bool negative = sig.Sign < 0, inexact = false;
        BigInteger a = BigInteger.Abs(sig);
        int d = DigitCount(a);
        // S = a × 10^k with exactly SigDigits digits (leading digit nonzero by construction; dropped digits round
        // by `mode`, TRUNCATION for a MOVE, §2023:14.6.8.4 GR2 → §2023:13.18.40's alignment / truncation rules); the
        // exponent that keeps the value:
        // value = a × 10^exp10 = (S × 10^−SigScale) × 10^E  ⇒  E = d + exp10 + SigScale − SigDigits.
        int k = mask.SigDigits - d;
        int e = d + exp10 + mask.SigScale - mask.SigDigits;
        var tenK = BigInteger.Pow(10, Math.Abs(k));
        // k < 0 drops digits: the signed value goes to the kernel, because TOWARD-GREATER and TOWARD-LESSER depend
        // on the sign and the kernel takes the away-from-zero step from it (§2023:14.7.4.3 rules 3, 8 and 9).
        // §2023:14.7.4.3 GR7: PROHIBITED and a nonzero dropped tail is the Inexact outcome, never a rounding, so the kernel,
        // which raises for PROHIBITED, is asked for the truncation the outcome's image carries, and each
        // caller acts on the outcome (the Try form answers false, the unchecked store raises).
        inexact = k < 0 && mode == CobolRounding.Prohibited && !(a % tenK).IsZero;
        var s = k >= 0 ? a * tenK
            : BigInteger.Abs(CobolNum.RoundDiv(sig, tenK, mode == CobolRounding.Prohibited ? CobolRounding.Truncation : mode));
        if (k < 0)
        {
            if (DigitCount(s) > mask.SigDigits)     // rounded up past the last digit: 9.99|5 → 10.00
            {
                s /= 10;
                e++;
            }
        }
        int maxExp = mask.MaxExp;
        if (e > maxExp)   // the pinned saturated image
            return new NormalizedFloat(false, negative, Pow10.AsWide(mask.SigDigits) - 1, maxExp, FloatStoreOutcome.Overflow);
        if (e < -maxExp) return NearestTheBottom(a.ToString(System.Globalization.CultureInfo.InvariantCulture), exp10, negative, mask, mode);
        return new NormalizedFloat(false, negative, (Int128)s, e, inexact ? FloatStoreOutcome.Inexact : FloatStoreOutcome.Ok);
    }

    /// <summary>A nonzero magnitude, its <paramref name="digits"/> × 10^<paramref name="exp10"/>, below the item's smallest nonzero one, 1 at the lowest exponent:
    /// the mode chooses between the two values around it, zero and that one ("rounded to the nearest value that can be represented in the
    /// resultant identifier", §2023:14.7.4.3 GR4, and its siblings). A value the mode rounds to zero is the underflow, and it is zero that is
    /// stored (§2023:14.9.25.4 GR6d 4 b, "is treated as zero"; a MOVE truncates), so §2023:13.18.8.4 GR1 blanks. Under PROHIBITED neither is the
    /// value's exact representation (GR7).</summary>
    private static NormalizedFloat NearestTheBottom(string digits, int exp10, bool negative, FloatMask mask, CobolRounding mode)
    {
        if (mode == CobolRounding.Prohibited) return new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Inexact);
        // The smallest nonzero value is 10^bottom, and half of it is 5 at the next lower position: a value whose leading digit stands below that
        // position is under the half, and one whose leading digit stands at it compares with it as its digits do with "5".
        int bottom = mask.SigDigits - 1 - mask.SigScale - mask.MaxExp;
        int againstHalf = digits.Length - 1 + exp10 < bottom - 1 ? -1 : string.CompareOrdinal(digits.TrimEnd('0'), "5");
        return RoundingRule.Bumps(RoundingRule.StepOf(mode, negative), truncatedIsOdd: false, againstHalf)
            ? new NormalizedFloat(false, negative, Pow10.AsWide(mask.SigDigits - 1), -mask.MaxExp, FloatStoreOutcome.Ok)
            : new NormalizedFloat(true, false, 0, 0, FloatStoreOutcome.Underflow);
    }

    /// <summary>§2014:14.7.3.2 GR11a: under standard-decimal arithmetic, "If the rounding specification would result in a value that is
    /// farther from zero than is allowed for an SBIDI or SDIDI respectively, the EC-SIZE-OVERFLOW exception condition is set to exist, the
    /// size error condition exists, and the content of the resultant identifier is unchanged." The SDIDI's largest value has 34 nines, so
    /// a value the significand's fewer digits round up can pass it, and an item whose exponent has four digits would hold the result. The
    /// value itself when the rounding stays within the SDIDI, and when another condition is the store's outcome ("no other exception
    /// condition has been raised in the rounding process"). The rule is COBOL-2014's alone.</summary>
    /// <param name="value">The value to round.</param>
    /// <param name="mask">The picture of the item.</param>
    /// <param name="mode">The rounding of the digits the significand has no position for.</param>
    [GeneratedCodeCallable]
    public static CobolDec RoundWithinSdidi(CobolDec value, FloatMask mask, CobolRounding mode)
    {
        var n = NormalizeFloat(value.Sig, value.Exp, mask, mode);
        return n is { Zero: false, Outcome: FloatStoreOutcome.Ok } && n.Exponent - mask.SigScale + mask.SigDigits - 1 > CobolDec.MaxAdjustedExp
            ? throw CobolSizeError.RoundedPastSdidi()
            : value;
    }

    /// <summary>The value a floating-point numeric-edited item holds for <paramref name="value"/> under TRUNCATION, the
    /// shape ISO §2023:14.9.12.4 GR6c asks of the subsidiary quotient of <c>DIVIDE ... GIVING identifier-3 REMAINDER</c> when
    /// identifier-3 is such an item: "derived from the quotient by truncation of digits at the least
    /// significant end and that has the same number of digits and the same decimal point location as the data item
    /// referenced by identifier-3". A floating-point item has no fixed decimal point location, only a significand of
    /// <c>SigDigits</c> digits normalized so that its leading digit is nonzero (§2023:14.6.8.4 GR1), so the quotient keeps its own
    /// leading <c>SigDigits</c> digits at its own exponent: +9.99E+99 holds 1/3000 as 3.33E-04, not as the 0.00 a fixed
    /// scale would leave. It is <see cref="FormatFloatStore(CobolDec, FloatMask, CobolRounding)"/>'s
    /// own normalization (<see cref="NormalizeFloat"/>) with the image left unwritten, so the subsidiary quotient and the
    /// stored one cannot disagree about the item's shape: a value past the exponent's range is the pinned saturated
    /// content and one nearer to zero than the item can hold is zero, exactly as the store leaves them.</summary>
    /// <param name="value">The quotient.</param>
    /// <param name="mask">The picture of the item.</param>
    [GeneratedCodeCallable]
    public static CobolDec TruncateToFloatShape(CobolDec value, FloatMask mask)
    {
        var n = NormalizeFloat(value.Sig, value.Exp, mask, CobolRounding.Truncation);
        if (n.Zero) return new CobolDec(0, 0);
        // The mask's own SigScale is the significand's decimal point location: value = ±S × 10^(E − SigScale).
        return new CobolDec(n.Negative ? -n.Significand : n.Significand, n.Exponent - mask.SigScale);
    }

    /// <summary>Render a normalized significand digit string and exponent into the mask (dot-canonical).</summary>
    private static string RenderFloat(FloatMask mask, bool negative, string sigDigits, int e)
    {
        var sb = new StringBuilder(mask.Length);
        int next = 0;
        foreach (char c in mask.SigPattern)
        {
            switch (c)
            {
                case '9': sb.Append(sigDigits[next++]); break;
                case '+': sb.Append(negative ? '-' : '+'); break;   // Table 8 fixed insertion
                case '-': sb.Append(negative ? '-' : ' '); break;
                // Simple insertion from the one set (§2023:13.18.40.5 GR3, Table 7's "Simple insertion … for the
                // significand part"), 'B' inserts a space, '0' '/' ',' insert themselves, and an IS-form PICTURE
                // EDITING character-1 inserts its whole literal-1 (rule 3: "if literal-1 is specified, character-1"
                // is a simple insertion symbol; GR14 'es' counts literal-1's size). The FOR form
                // never reaches here: §2023:13.18.40.3 SR12 bars extended editing sign control symbols from this form
                // (FloatEditedPicture.AnalyzeFloatEdited, COBOL1658). '.' is special insertion (rule 4) and falls to
                // the default, which copies every remaining mask character verbatim.
                default:
                    if (CobolEdit.RuleFor(c, mask.Edits) is { SimpleInsertion: true } r) sb.Append(r.Pos);
                    else sb.Append(CobolEdit.TrySimpleInsertion(c, null, out char ins) ? ins : c);
                    break;
            }
        }
        sb.Append('E');
        sb.Append(e < 0 ? '-' : '+');
        sb.Append(Math.Abs(e).ToString().PadLeft(mask.ExpDigits, '0'));
        return sb.ToString();
    }

    /// <summary>De-edit a floating-point numeric-edited image (ISO §2023:14.9.25.4 GR5): the significand's digit positions
    /// and sign, the 'E', the exponent's sign and digits, back to the exact value <c>±S × 10^(E − SigScale)</c>.
    /// An all-spaces image of an item with BLANK WHEN ZERO is that item's zero
    /// (§2023:13.18.8.4 GR3: the sending data item's "value … is considered to be zero"). Under EC-DATA-INCOMPATIBLE
    /// checking (§2023:14.6.13.2 GR4: content "not a possible result for any editing operation in that data item"),
    /// the image is verified to be an editing result by re-editing: <see cref="FormatFloatCore"/>
    /// of the de-edited value, with the item's BLANK WHEN ZERO, must reproduce it, so a significand that §2023:14.6.8.4 GR1
    /// would have normalized (a leading zero on a nonzero value), a nonzero exponent on a zero value and every
    /// misplaced character are one and the same mismatch, and the fatal exception is raised before any receiver is
    /// written. With checking off a non-digit contributes zero (the tolerant direction the zoned/packed decoders take).</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="mask">The picture of the item.</param>
    [GeneratedCodeCallable]
    public static CobolDec DeEditFloat(string image, FloatMask mask)
    {
        CobolDec value = DeEditFloatCore(image, mask, verify: RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible),
            out string? incompatible);
        if (incompatible is not null) RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, incompatible);
        return value;
    }

    /// <summary>Whether a floating-point numeric-edited item's content is one its PICTURE admits (ISO §2023:13.18.40.4 GR15, the format validation
    /// stage of a VALIDATE statement): a possible result of editing into the picture, the test <see cref="DeEditFloat"/> makes under
    /// EC-DATA-INCOMPATIBLE checking (§2023:14.6.13.2 GR4), raising nothing.</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="mask">The picture of the item.</param>
    [GeneratedCodeCallable]
    public static bool FloatConformsToPicture(string image, FloatMask mask)
    {
        DeEditFloatCore(image, mask, verify: true, out string? incompatible);
        return incompatible is null;
    }

    /// <summary>The de-editing walk of <see cref="DeEditFloat"/>; with <paramref name="verify"/>, <paramref name="incompatible"/> names a content
    /// that is not a possible editing result (null otherwise), and nothing is raised here.</summary>
    private static CobolDec DeEditFloatCore(string image, FloatMask mask, bool verify, out string? incompatible)
    {
        incompatible = null;
        if (mask.BlankWhenZero && CobolEdit.IsBlanked(image)) return new CobolDec(0, 0);   // §2023:13.18.8.4 GR3
        if (mask.CommaMode) image = CobolEdit.SwapSeparators(image);
        bool negative = false;
        BigInteger s = BigInteger.Zero;
        int i = 0;
        char At() => i < image.Length ? image[i] : (char)0;
        foreach (char c in mask.SigPattern)
        {
            // An IS-form character-1 stands for its whole literal-1 (GR14 'es'): it holds no digit and no sign.
            if (CobolEdit.RuleFor(c, mask.Edits) is { SimpleInsertion: true } r)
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
        for (int k = 0; k < mask.ExpDigits; k++)
        {
            char ch = At(); i++;
            if (char.IsAsciiDigit(ch)) e = e * 10 + (ch - '0');
        }
        if (expNeg) e = -e;
        if (verify)
        {
            // The image's own digits fit the mask, so the round trip drops none and the mode is moot.
            string expected = FormatFloatCore(NormalizeFloat(negative ? -s : s, e - mask.SigScale, mask, CobolRounding.Truncation), mask, out _);
            if (expected != image)
                incompatible = $"the content '{image}' is not a possible result of editing into {mask.Picture} (a de-editing MOVE, ISO §2023:14.6.13.2 GR4)";
        }
        // The significand's digits fit Int128 (≤ 36 digits, SR15).
        Int128 sig = (Int128)s;
        return new CobolDec(negative ? -sig : sig, e - mask.SigScale);
    }

    private static int DigitCount(BigInteger a) => a.IsZero ? 1 : a.ToString().Length;

    private static int Pow10Int(int n) { int r = 1; for (int i = 0; i < n; i++) r *= 10; return r; }
}
