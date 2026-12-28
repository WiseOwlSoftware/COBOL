// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The store semantics for a DYNAMIC LENGTH elementary item (ISO/IEC 1989:2023 §2023:8.5.1.10 / §2023:13.18.19): a
/// variable-length, minimum-length-zero <c>PIC X</c> or <c>PIC N</c> string whose current length varies at
/// runtime and is never space-padded to a fixed width (the difference from <see cref="CobolString"/>). Typed-native:
/// the item is a native .NET <see cref="string"/> field; this helper carries only the receiving-store rule. A
/// dynamic-length item read as a sender, in a comparison, under reference modification, or in FUNCTION
/// LENGTH/BYTE-LENGTH uses the plain string at its current length (§2023:8.5.1.10.4): through <see cref="Agree"/> when
/// the read's description does not own the storage (a LINKAGE formal, a shared cell-backed member), whose
/// DYNAMIC LENGTH clause the content may not agree with (§2023:14.6.13.2 GR5).
/// <para>Every entry point takes the item's maximum size (§2023:8.5.1.10.1), never "the LIMIT phrase or a sentinel".
/// <see cref="MaxSizeOf"/> is the one place that rule is written, and <see cref="MaxLength"/> is the implementor
/// maximum it falls back to, so a dynamic-length item always has a real bound and the <c>(int)</c> narrowings
/// below are safe by construction. A <c>-1</c>
/// "no LIMIT phrase" sentinel would skip the clamp entirely, so a SET SIZE request of 2³²+k would silently wrap to k
/// and a request between <see cref="int.MaxValue"/> and 2³² would throw a raw <c>ArgumentOutOfRangeException</c> out of
/// generated code.</para>
/// </summary>
[GeneratedCodeCallable]
public static class CobolDynString
{
    /// <summary>The implementor maximum number of characters a dynamic-length elementary item can contain:
    /// §2023:8.5.1.10.1's third candidate ("the maximum permitted by the implementor"), §2023:13.18.19.4 GR2's
    /// implementor-defined maximum when no LIMIT phrase is written, and Annex A.1 required-and-documented item 62.
    /// It is the carrier's own ceiling: the item is a .NET <see cref="string"/>, whose maximum length is
    /// <c>0x3FFFFFDF</c> characters, the same "the carrier's headroom IS the implementor maximum" determination
    /// <see cref="CobolDynTable{T}.MaxOccurrences"/> records for a dynamic-capacity table. Documented
    /// in <c>docs/conformance</c> §7 row <c>DOC-A.1-62</c>, which <c>DynamicLengthTests</c> pins against
    /// this constant so the number and its determination cannot drift apart.</summary>
    public const int MaxLength = 0x3FFF_FFDF;

    /// <summary>§2023:8.5.1.10.1: the maximum size of a dynamic-length elementary item, which "is smallest of": "the value
    /// declared in the LIMIT phrase", "the largest integer that can be stored in an item of the usage specified in
    /// the PREFIXED phrase", "the maximum permitted by the implementor". <paramref name="limitPhrase"/> is
    /// integer-1 of the LIMIT phrase (§2023:13.18.19.4 GR2) or null when the phrase is absent; it arrives as an
    /// <see cref="Int128"/> so a literal far past <see cref="int"/> is compared at its written value rather than
    /// narrowed first. <paramref name="prefixedMaximum"/> is the PREFIXED candidate: the largest integer the length
    /// field of the item's dynamic-length-structure-name can hold (§2023:12.3.7.4 GR18), or null when the item names no
    /// structure or its structure has no PREFIXED phrase. One producer, so every consumer (the
    /// binder, the emitters and the two helpers below) sees a real bound in <c>[0, MaxLength]</c> and nothing needs
    /// a "no LIMIT" special case.</summary>
    /// <param name="limitPhrase">The integer of the LIMIT phrase, or null without the phrase.</param>
    /// <param name="prefixedMaximum">The largest number the length field of the PREFIXED phrase holds, or null without the
    /// phrase.</param>
    public static int MaxSizeOf(Int128? limitPhrase, long? prefixedMaximum = null)
    {
        Int128 bound = MaxLength;
        if (limitPhrase is { } lim && lim < bound) bound = lim;
        if (prefixedMaximum is { } pre && pre < bound) bound = pre;
        return bound <= 0 ? 0 : (int)bound;
    }

    /// <summary>
    /// Store <paramref name="value"/> into a dynamic-length receiver (ISO §2023:8.5.1.10.4): the new content replaces the
    /// old and the new length is the sending length, truncated on the right to <paramref name="maxSize"/> characters
    /// ("if the maximum length is reached, the value is truncated on the right as necessary"). There is no padding:
    /// the minimum length is zero (§2023:13.18.19.4 GR1), so a short sender simply yields a short item. A null or
    /// zero-length sender yields length 0. <paramref name="maxSize"/> is the item's §2023:8.5.1.10.1 maximum size from
    /// <see cref="MaxSizeOf"/>: always a real bound in <c>[0, MaxLength]</c>, never a sentinel.
    /// </summary>
    /// <param name="value">The characters to store; null counts as empty.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    [GeneratedCodeCallable]
    public static string Store(string? value, int maxSize)
    {
        value ??= "";
        return value.Length > maxSize ? value[..maxSize] : value;
    }

    /// <summary><see cref="Store"/> of a value examined where it stands: only the characters the item takes are copied.</summary>
    /// <param name="value">The characters to store.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    [GeneratedCodeCallable]
    public static string StoreText(ExaminedText value, int maxSize) => value.Text(0, Math.Min(value.Length, maxSize));

    /// <summary>
    /// The sending read of a dynamic-length item whose storage another description may have written (ISO
    /// §2023:14.6.13.2 GR5): "When the internal format of a dynamic-length elementary item is not
    /// correctly formed or does not agree with the corresponding DYNAMIC LENGTH clause an EC-DATA-INCOMPATIBLE
    /// exception condition is set to exist." <paramref name="maxSize"/> is this description's §2023:8.5.1.10.1 maximum
    /// size; content longer than it does not agree, and with EC-DATA-INCOMPATIBLE checking enabled the fatal
    /// condition is raised through the one raise helper (with checking off the content stands, the result is
    /// undefined, §2023:14.6.13.1.1). The content is returned unchanged either way.
    /// <para>Length is the ONLY agreement fact the carrier can violate: the item is a managed
    /// <see cref="string"/>, so its "internal format" (a length and that many characters) is always correctly
    /// formed, and the minimum length is zero (§2023:13.18.19.4 GR1), so no content is too short. Content stored
    /// through the same description always agrees, because every store truncates to the maximum
    /// (<see cref="Store"/>), which is why only a read through a description that does not own the storage (a
    /// LINKAGE formal, a member of a shared cell-backed area) renders through here.</para>
    /// </summary>
    /// <param name="value">The characters of the item; null counts as empty.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    [GeneratedCodeCallable]
    public static string Agree(string? value, int maxSize)
    {
        value ??= "";
        AgreedLength(value.Length, maxSize);
        return value;
    }

    /// <summary><see cref="Agree"/> of a content examined where it stands.</summary>
    /// <param name="value">The content of the item.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    [GeneratedCodeCallable]
    public static ExaminedText AgreeText(ExaminedText value, int maxSize)
    {
        AgreedLength(value.Length, maxSize);
        return value;
    }

    /// <summary><see cref="Agree"/> of content that is not read whole: its <paramref name="length"/>, unchanged.</summary>
    /// <param name="length">The number of characters of the item.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    [GeneratedCodeCallable]
    public static int AgreedLength(int length, int maxSize)
    {
        if (length > maxSize && RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                $"a dynamic-length item holds {length} characters and its DYNAMIC LENGTH clause allows at most "
                + $"{maxSize} (ISO §2023:14.6.13.2 GR5)");
        return length;
    }

    /// <summary>
    /// SET [SIZE OF] data-name-3 TO n (ISO §2023:14.9.39 Format 16, GR37-GR39): set the current length of a
    /// dynamic-length item. The amount arrives on the carrier arithmetic-expression-5 evaluated on (the
    /// <see cref="double"/> here, a <see cref="CobolDec"/>, or a scaled <see cref="Int128"/>/<see cref="UInt128"/>
    /// below), never narrowed first: the GR37 sign test and GR38's comparison with the maximum size are asked of the
    /// evaluated value, so a fractional negative in (−1,0) still takes GR37's leg and 2.5 against a maximum of 2 is
    /// still above it, and the non-integer truncation reads the value in its own domain, a binary64 image of
    /// 2.99999999999999999 is 3.0, whose truncation is the wrong length (the same discipline as
    /// <see cref="CobolTiming.ContinueAfter(double, FloatKind, bool)"/>).
    /// GR39: growing initializes the added positions to SPACES (the national space is U+0020 under the Latin-1
    /// identity), never restoring previously-truncated content; shrinking drops the trailing positions.
    /// GR37, when the evaluated value does not evaluate to a nonnegative number (a NaN is no number) the length is
    /// set to 0 and the nonfatal EC-STORAGE-NOT-AVAIL is raised; GR37's second sentence, "truncated to the nearest
    /// integer", is applied as TRUNCATION toward zero and nothing is raised for the discarded fraction, the
    /// standard's own TRUNCATION rounding mode is defined by the same words (§2023:14.7.4.3 GR10 "rounded to the nearest
    /// value nearer to zero"; docs/conformance determination D-SET-SIZE-TRUNCATION). GR38: a value above
    /// <paramref name="maxSize"/> (the §2023:8.5.1.10.1 maximum size of data-name-3) is clamped to that maximum and the
    /// same nonfatal EC-STORAGE-NOT-AVAIL is raised. The stored value is identical whether or not checking is on;
    /// checking only governs the observable exception status and the §2023:14.6.13.1.4 #3 declarative.
    /// <para>GR38's third leg is implemented, not assumed away: "If the amount of storage required to expand the
    /// size of data-name-3 is not available, the size of data-name-3 is not changed, and an EC-STORAGE-NOT-AVAIL
    /// exception condition is set to exist." <see cref="MaxLength"/> is the carrier's ceiling, not a promise that
    /// the host can hand over two gigabytes, so the growth allocation is the place where "not available" becomes
    /// observable, an <see cref="OutOfMemoryException"/> there returns the item unchanged with the condition set,
    /// rather than escaping into generated code.</para>
    /// <para><paramref name="notAvailable"/> says whether the condition is set to exist. The caller stores the result and then
    /// raises (<see cref="SizeNotAvailable"/>): "the length of data-name-3 is set to the maximum size allowed and an
    /// EC-STORAGE-NOT-AVAIL exception condition is set to exist", in that order, whatever a declarative then does.</para>
    /// <para>"Checking was enabled at this statement" does not arrive as a positional argument: that would make this the
    /// one nonfatal raise site that cannot reach a USE declarative, because §2023:14.6.13.1.1's rule is applied by
    /// <c>ExceptionEngine</c> per (ambient flag, exception-name) pair, and a site outside that pair also sits outside
    /// the §2023:14.6.13.1.4 #3 selection the pair runs.</para>
    /// </summary>
    /// <param name="current">The characters the item holds now; null counts as empty.</param>
    /// <param name="newLen">The length the SET statement gives, in characters.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size, or the storage cannot be had.</param>
    [GeneratedCodeCallable]
    public static string SetSize(string? current, double newLen, int maxSize, out bool notAvailable) =>
        Resized(current, NewSize(newLen, maxSize, out notAvailable), ref notAvailable);

    /// <summary>The length <see cref="SetSize(string?, double, int, out bool)"/> gives the item, by GR37 and GR38.</summary>
    /// <param name="newLen">The length the SET statement gives, in characters.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size.</param>
    [GeneratedCodeCallable]
    public static int NewSize(double newLen, int maxSize, out bool notAvailable)
    {
        // A NaN is not a number, so it "does not evaluate to a nonnegative number" (GR37's leg) yet it fails both
        // comparisons a plain `< 0` / `> max` pair would make and would fall to a narrowing that saturates it to 0
        // silently: the length comes out right and the condition is never set. The infinities need
        // no screen: −∞ is below zero (GR37) and +∞ is above every maximum size (GR38's clamp).
        bool negative = double.IsNaN(newLen) || newLen < 0.0;
        long whole = CobolNum.PositionOf(newLen);
        var leg = Classify(negative, whole, CobolNum.HasFraction(newLen), maxSize);
        return SizeOf(leg, whole, maxSize, out notAvailable);
    }

    /// <summary>The <see cref="SetSize(string?, double, int, out bool)"/> twin for an amount that evaluated as a standard
    /// decimal (§2023:8.8.1.5 SDIDI): the sign is the significand's and the whole part is the saturating truncation
    /// <see cref="CobolNum.PositionOf(CobolDec)"/> reads, so 10^40 is above every maximum size and not the zero its
    /// 38 low-order digits make.</summary>
    /// <param name="current">The characters the item holds now; null counts as empty.</param>
    /// <param name="newLen">The length the SET statement gives, in characters.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size, or the storage cannot be had.</param>
    [GeneratedCodeCallable]
    public static string SetSize(string? current, CobolDec newLen, int maxSize, out bool notAvailable) =>
        Resized(current, NewSize(newLen, maxSize, out notAvailable), ref notAvailable);

    /// <summary>The length <see cref="SetSize(string?, CobolDec, int, out bool)"/> gives the item, by GR37 and GR38.</summary>
    /// <param name="newLen">The length the SET statement gives, in characters.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size.</param>
    [GeneratedCodeCallable]
    public static int NewSize(CobolDec newLen, int maxSize, out bool notAvailable)
    {
        long whole = CobolNum.PositionOf(newLen);
        var leg = Classify(newLen.Sig < 0, whole, newLen.HasFraction, maxSize);
        return SizeOf(leg, whole, maxSize, out notAvailable);
    }

    /// <summary>The <see cref="SetSize(string?, double, int, out bool)"/> twin for an amount held as a scaled integer (a
    /// fixed-point item or expression: <paramref name="unscaled"/> × 10^-<paramref name="scale"/>). The sign and the
    /// fraction are the exact value's, never a binary64 image's.</summary>
    /// <param name="current">The characters the item holds now; null counts as empty.</param>
    /// <param name="unscaled">The length the SET statement gives, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size, or the storage cannot be had.</param>
    [GeneratedCodeCallable]
    public static string SetSize(string? current, Int128 unscaled, int scale, int maxSize, out bool notAvailable) =>
        Resized(current, NewSize(unscaled, scale, maxSize, out notAvailable), ref notAvailable);

    /// <summary>The length <see cref="SetSize(string?, Int128, int, int, out bool)"/> gives the item, by GR37 and GR38.</summary>
    /// <param name="unscaled">The length the SET statement gives, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size.</param>
    [GeneratedCodeCallable]
    public static int NewSize(Int128 unscaled, int scale, int maxSize, out bool notAvailable)
    {
        long whole = CobolNum.PositionOf(unscaled, scale);
        var leg = Classify(unscaled < 0, whole, CobolNum.HasFraction(unscaled, scale), maxSize);
        return SizeOf(leg, whole, maxSize, out notAvailable);
    }

    /// <summary>The <see cref="SetSize(string?, Int128, int, int, out bool)"/> twin for an unsigned-wide amount (a 16-byte
    /// unsigned COMP-5 item's [0, 2^128) range): never negative, and every value past the <see cref="long"/> range is
    /// above every maximum size, where an <see cref="Int128"/> cast of a value at or above 2^127 would go negative.</summary>
    /// <param name="current">The characters the item holds now; null counts as empty.</param>
    /// <param name="unscaled">The length the SET statement gives, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size, or the storage cannot be had.</param>
    [GeneratedCodeCallable]
    public static string SetSize(string? current, UInt128 unscaled, int scale, int maxSize, out bool notAvailable) =>
        Resized(current, NewSize(unscaled, scale, maxSize, out notAvailable), ref notAvailable);

    /// <summary>The length <see cref="SetSize(string?, UInt128, int, int, out bool)"/> gives the item, by GR37 and GR38.</summary>
    /// <param name="unscaled">The length the SET statement gives, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="notAvailable">Whether EC-STORAGE-NOT-AVAIL is to be set: the length is negative or above the maximum size.</param>
    [GeneratedCodeCallable]
    public static int NewSize(UInt128 unscaled, int scale, int maxSize, out bool notAvailable)
    {
        long whole = CobolNum.PositionOf(unscaled, scale);
        var leg = Classify(false, whole, CobolNum.HasFraction(unscaled, scale), maxSize);
        return SizeOf(leg, whole, maxSize, out notAvailable);
    }

    /// <summary>Which of GR37 / GR38 the evaluated amount takes. <paramref name="whole"/> is the toward-zero
    /// truncation GR37's second sentence calls for, saturated to <see cref="long"/> so an out-of-range request stays
    /// out of range. GR37's test is on the evaluated value (<paramref name="negative"/>); so is GR38's "greater than
    /// the maximum size": the truncation exceeds the maximum, or, at the maximum, a nonzero fraction lifts the
    /// evaluated value above it.</summary>
    private static Leg Classify(bool negative, long whole, bool hasFraction, int maxSize) =>
        negative ? Leg.NotNonnegative
        : whole > maxSize || (whole == maxSize && hasFraction) ? Leg.AboveMaximum
        : Leg.InRange;

    private enum Leg { InRange, NotNonnegative, AboveMaximum }

    /// <summary>The nonfatal EC-STORAGE-NOT-AVAIL of GR37 and GR38, raised after the item took its new length: the rules
    /// set the length and then set the condition to exist, so a declarative sees the new length and one that executes
    /// RESUME does not undo it. One raise per statement.</summary>
    [GeneratedCodeCallable]
    public static void SizeNotAvailable() =>
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.StorageNotAvail,
            "SET SIZE: the evaluated length is not a nonnegative number, exceeds the item's maximum size, or needs storage "
            + "that is not available (ISO §2023:14.9.39.4 GR37 and GR38, Format 16)");

    /// <summary>The new length once the leg is known: 0 (GR37), the maximum (GR38), or the truncated whole part.</summary>
    private static int SizeOf(Leg leg, long whole, int maxSize, out bool notAvailable)
    {
        notAvailable = leg != Leg.InRange;
        // 0 ≤ whole ≤ maxSize ≤ MaxLength on the in-range leg, so the narrowing is exact: GR37's toward-zero
        // truncation of a non-integer value, and nothing else. This is the whole point of MaxSizeOf: the bound is
        // applied before any narrowing, on the value as written.
        return leg switch { Leg.NotNonnegative => 0, Leg.AboveMaximum => maxSize, _ => (int)whole };
    }

    /// <summary><paramref name="current"/> at the length <paramref name="size"/> (GR39): shrinking drops the trailing positions, growing adds spaces unless the host cannot hand
    /// over the storage (GR38 third sentence).</summary>
    internal static string Resized(string? current, int size, ref bool notAvailable)
    {
        current ??= "";
        if (size <= current.Length) return current[..size];
        try
        {
            return current.PadRight(size);
        }
        catch (OutOfMemoryException)
        {
            notAvailable = true;
            return current;
        }
    }
}
