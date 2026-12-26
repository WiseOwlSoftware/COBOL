// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE EXACT INTRINSIC FAMILY ON THE EXACT WIDE INTERMEDIATE (docs/CONFORMANCE.md DOC-A.1-123): the bodies
/// of ABS, SIGN, INTEGER, INTEGER-PART, FRACTION-PART, MOD, REM, MAX, MIN, ORD-MAX, ORD-MIN, SUM, RANGE, MEAN, MEDIAN and MIDRANGE
/// over <see cref="CobolWide"/> values, for a call whose argument is an arithmetic expression whose exact value passes the
/// <see cref="Int128"/> carrier (a nested product of 39 to 77 digits). They are the <c>…Scaled</c> bodies of
/// <c>CobolIntrinsics.Exact.cs</c> and <c>CobolIntrinsics.Select.cs</c> on the wider carrier, with the same contracts: the
/// variadic entries take arguments ALREADY ALIGNED by the emitter to one common scale, and the unary ones take the
/// argument's own scale.
/// <para>WHY THEY EXIST. Under native arithmetic the method of evaluating "all integer and numeric functions" is the
/// implementor's (ISO/IEC 1989:2023 §2023:8.8.1.3), and so, by §2023:15.4.1, are "the characteristics and representation of the
/// returned value". For that latitude CLAUDE.md rule 1 makes GnuCOBOL the answer, and GnuCOBOL evaluates a function's argument
/// expression into an arbitrary-precision temporary, so <c>FUNCTION ABS (BIG * BIG * K3)</c> of 18-, 18- and 3-digit items is
/// every digit of the 39-digit product. An argument lowered to the 34-digit SDIDI by
/// round-to-odd would make the function answer from that image: ABS would show <c>…100000</c> for <c>…000999</c> and
/// <c>MOD (BIG * BIG * K3, 1000)</c> would be 0 for 999.</para>
/// <para>Every constructive step is <see cref="CobolWide"/>'s own, which raises EC-SIZE-OVERFLOW rather than wrap (§2023:14.7.5
/// case 5, A.1 item 179); the compiler routes a call here only when the arguments' digit bounds prove the work fits
/// <see cref="CobolWide.MaxDigits"/> (<c>IntrinsicCarrierRules.WideLaneDigitBound</c>), so that raise is never reached on a
/// value the SDIDI would have carried.</para>
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>MAX (§2023:15.59.4): the content of the argument having the greatest value, at the common scale.</summary>
    [GeneratedCodeCallable]
    public static CobolWide MaxWide(params ReadOnlySpan<CobolWide> xs) => xs[ExtremeIndex(new WideOrder(xs), true, "MAX")];

    /// <summary>MIN (§2023:15.63.4): the content of the argument having the least value, at the common scale.</summary>
    [GeneratedCodeCallable]
    public static CobolWide MinWide(params ReadOnlySpan<CobolWide> xs) => xs[ExtremeIndex(new WideOrder(xs), false, "MIN")];

    /// <summary>ORD-MAX (§2023:15.71.4): the ordinal position of the argument having the greatest value.</summary>
    [GeneratedCodeCallable]
    public static long OrdMaxWide(params ReadOnlySpan<CobolWide> xs) => ExtremeIndex(new WideOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>ORD-MIN (§2023:15.72.4): the ordinal position of the argument having the least value.</summary>
    [GeneratedCodeCallable]
    public static long OrdMinWide(params ReadOnlySpan<CobolWide> xs) => ExtremeIndex(new WideOrder(xs), false, "ORD-MIN") + 1;
}
