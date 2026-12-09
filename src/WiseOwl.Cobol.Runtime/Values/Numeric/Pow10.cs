// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The ONE power-of-ten source for the runtime (DESIGN-runtime-library §2.3): the type-shaped views over
/// constant tables. Replaces the six identical multiply-loop copies that recomputed
/// these compile-time constants on every numeric store/rescale/format (<c>CobolNum.Pow10/Pow10Wide</c>,
/// <c>CobolDec.Pow10</c>, <c>CobolDate.Pow10</c>, <c>CobolIntrinsics.Pow10D/Pow10I</c>, <c>CobolFloat.Pow10</c>).
/// Every value is the exact power (the tests recompute each with BigInteger.Pow), so it is
/// bit-identical to what the cumulative ×10 loops produced. ⛔ AN OUT-OF-TABLE EXPONENT IS A LOUD FAILURE, NEVER A VALUE
/// (kb/Work PB2633, PB648): the fallback loop the tables replaced silently WRAPPED the Int128 past 10^38 and
/// answered 1 for a negative exponent, so a caller that forgot a bound — the codomain clamp kb/Work PB3829 later
/// retired, at a trailing-P receiver's scale of -2, asked for 10^39 — computed with a plausible wrong power. A caller that can
/// legitimately reach an out-of-table exponent handles that case itself, where the scale is known.
/// </summary>
internal static class Pow10
{
    // Switch arms of constants, not arrays: a static array can be written after its initializer ran, and the [CorrectlyRounded] walk (kb/Work PB6898 decision 5) accepts no such table.
    // A ReadOnlySpan over constant data is no help here: an unoptimized JIT does not expand it and allocates on every read (NumericImageAllocationTests). Pow10RangeTests recomputes every arm with BigInteger.Pow.

    /// <summary>10^<paramref name="n"/> as an <see cref="Int128"/> (n in 0..38 — the wide intermediate range,
    /// DESIGN §18 #4; an out-of-range n throws — 10^39 does not fit the carrier and a negative power is
    /// not an integer).</summary>
    /// <exception cref="ArgumentOutOfRangeException"><paramref name="n"/> is outside 0..38.</exception>
    public static Int128 AsWide(int n)
    {
        return n switch
        {
            0 => new Int128(0x0000000000000000, 0x0000000000000001),
            1 => new Int128(0x0000000000000000, 0x000000000000000A),
            2 => new Int128(0x0000000000000000, 0x0000000000000064),
            3 => new Int128(0x0000000000000000, 0x00000000000003E8),
            4 => new Int128(0x0000000000000000, 0x0000000000002710),
            5 => new Int128(0x0000000000000000, 0x00000000000186A0),
            6 => new Int128(0x0000000000000000, 0x00000000000F4240),
            7 => new Int128(0x0000000000000000, 0x0000000000989680),
            8 => new Int128(0x0000000000000000, 0x0000000005F5E100),
            9 => new Int128(0x0000000000000000, 0x000000003B9ACA00),
            10 => new Int128(0x0000000000000000, 0x00000002540BE400),
            11 => new Int128(0x0000000000000000, 0x000000174876E800),
            12 => new Int128(0x0000000000000000, 0x000000E8D4A51000),
            13 => new Int128(0x0000000000000000, 0x000009184E72A000),
            14 => new Int128(0x0000000000000000, 0x00005AF3107A4000),
            15 => new Int128(0x0000000000000000, 0x00038D7EA4C68000),
            16 => new Int128(0x0000000000000000, 0x002386F26FC10000),
            17 => new Int128(0x0000000000000000, 0x016345785D8A0000),
            18 => new Int128(0x0000000000000000, 0x0DE0B6B3A7640000),
            19 => new Int128(0x0000000000000000, 0x8AC7230489E80000),
            20 => new Int128(0x0000000000000005, 0x6BC75E2D63100000),
            21 => new Int128(0x0000000000000036, 0x35C9ADC5DEA00000),
            22 => new Int128(0x000000000000021E, 0x19E0C9BAB2400000),
            23 => new Int128(0x000000000000152D, 0x02C7E14AF6800000),
            24 => new Int128(0x000000000000D3C2, 0x1BCECCEDA1000000),
            25 => new Int128(0x0000000000084595, 0x161401484A000000),
            26 => new Int128(0x000000000052B7D2, 0xDCC80CD2E4000000),
            27 => new Int128(0x00000000033B2E3C, 0x9FD0803CE8000000),
            28 => new Int128(0x00000000204FCE5E, 0x3E25026110000000),
            29 => new Int128(0x00000001431E0FAE, 0x6D7217CAA0000000),
            30 => new Int128(0x0000000C9F2C9CD0, 0x4674EDEA40000000),
            31 => new Int128(0x0000007E37BE2022, 0xC0914B2680000000),
            32 => new Int128(0x000004EE2D6D415B, 0x85ACEF8100000000),
            33 => new Int128(0x0000314DC6448D93, 0x38C15B0A00000000),
            34 => new Int128(0x0001ED09BEAD87C0, 0x378D8E6400000000),
            35 => new Int128(0x0013426172C74D82, 0x2B878FE800000000),
            36 => new Int128(0x00C097CE7BC90715, 0xB34B9F1000000000),
            37 => new Int128(0x0785EE10D5DA46D9, 0x00F436A000000000),
            38 => new Int128(0x4B3B4CA85A86C47A, 0x098A224000000000),
            _ => throw OutOfTable(nameof(AsWide), n, 38),
        };
    }

    /// <summary>5^<paramref name="n"/> as an <see cref="Int128"/> (n in 0..54 — 5^54 &lt; 2^126, the widest power
    /// of five the carrier holds; an out-of-table n throws, as <see cref="AsWide"/> does). This is 10^n's ODD COFACTOR
    /// (10^n = 5^n·2^n), which is what an EXACT binary64 expansion needs: a double is ±m·2^e, so
    /// m·10^n = m·5^n·2^(e+n) turns a decimal rescaling into ONE integer multiply and ONE shift with no rounding
    /// anywhere (<c>CobolFloat.TryExactScaled</c>, kb/Work PB623).
    /// <para>⛔ THERE IS DELIBERATELY NO <c>double</c> VIEW HERE ANY MORE. The 10^n-as-double table this replaced
    /// existed only to scale a binary64 before landing it in a fixed-point receiver, and that multiply is exactly
    /// the defect PB623 removed: past 2^53 the PRODUCT is rounded, so the landing answered with a value the sender
    /// never held. (The table was doubly unfit for it — built by a cumulative ×10 recurrence, its entries past
    /// 10^22 are not even the correctly-rounded powers of ten.) A caller that wants 10^n as a double is either
    /// converting a scaled value — <c>CobolFloat.ScaledToDouble</c>, whose own exact-power table is bounded at
    /// 10^22 for that reason — or reintroducing PB623.</para></summary>
    /// <exception cref="ArgumentOutOfRangeException"><paramref name="n"/> is outside 0..54.</exception>
    public static Int128 FiveAsWide(int n)
    {
        return n switch
        {
            0 => new Int128(0x0000000000000000, 0x0000000000000001),
            1 => new Int128(0x0000000000000000, 0x0000000000000005),
            2 => new Int128(0x0000000000000000, 0x0000000000000019),
            3 => new Int128(0x0000000000000000, 0x000000000000007D),
            4 => new Int128(0x0000000000000000, 0x0000000000000271),
            5 => new Int128(0x0000000000000000, 0x0000000000000C35),
            6 => new Int128(0x0000000000000000, 0x0000000000003D09),
            7 => new Int128(0x0000000000000000, 0x000000000001312D),
            8 => new Int128(0x0000000000000000, 0x000000000005F5E1),
            9 => new Int128(0x0000000000000000, 0x00000000001DCD65),
            10 => new Int128(0x0000000000000000, 0x00000000009502F9),
            11 => new Int128(0x0000000000000000, 0x0000000002E90EDD),
            12 => new Int128(0x0000000000000000, 0x000000000E8D4A51),
            13 => new Int128(0x0000000000000000, 0x0000000048C27395),
            14 => new Int128(0x0000000000000000, 0x000000016BCC41E9),
            15 => new Int128(0x0000000000000000, 0x000000071AFD498D),
            16 => new Int128(0x0000000000000000, 0x0000002386F26FC1),
            17 => new Int128(0x0000000000000000, 0x000000B1A2BC2EC5),
            18 => new Int128(0x0000000000000000, 0x000003782DACE9D9),
            19 => new Int128(0x0000000000000000, 0x00001158E460913D),
            20 => new Int128(0x0000000000000000, 0x000056BC75E2D631),
            21 => new Int128(0x0000000000000000, 0x0001B1AE4D6E2EF5),
            22 => new Int128(0x0000000000000000, 0x000878678326EAC9),
            23 => new Int128(0x0000000000000000, 0x002A5A058FC295ED),
            24 => new Int128(0x0000000000000000, 0x00D3C21BCECCEDA1),
            25 => new Int128(0x0000000000000000, 0x0422CA8B0A00A425),
            26 => new Int128(0x0000000000000000, 0x14ADF4B7320334B9),
            27 => new Int128(0x0000000000000000, 0x6765C793FA10079D),
            28 => new Int128(0x0000000000000002, 0x04FCE5E3E2502611),
            29 => new Int128(0x000000000000000A, 0x18F07D736B90BE55),
            30 => new Int128(0x0000000000000032, 0x7CB2734119D3B7A9),
            31 => new Int128(0x00000000000000FC, 0x6F7C40458122964D),
            32 => new Int128(0x00000000000004EE, 0x2D6D415B85ACEF81),
            33 => new Int128(0x00000000000018A6, 0xE32246C99C60AD85),
            34 => new Int128(0x0000000000007B42, 0x6FAB61F00DE36399),
            35 => new Int128(0x000000000002684C, 0x2E58E9B04570F1FD),
            36 => new Int128(0x00000000000C097C, 0xE7BC90715B34B9F1),
            37 => new Int128(0x00000000003C2F70, 0x86AED236C807A1B5),
            38 => new Int128(0x00000000012CED32, 0xA16A1B11E8262889),
            39 => new Int128(0x0000000005E0A1FD, 0x2712875988BECAAD),
            40 => new Int128(0x000000001D6329F1, 0xC35CA4BFABB9F561),
            41 => new Int128(0x0000000092EFD1B8, 0xD0CF37BE5AA1CAE5),
            42 => new Int128(0x00000002DEAF189C, 0x140C16B7C528F679),
            43 => new Int128(0x0000000E596B7B0C, 0x643C7196D9CCD05D),
            44 => new Int128(0x00000047BF19673D, 0xF52E37F2410011D1),
            45 => new Int128(0x00000166BB7F0435, 0xC9E717BB45005915),
            46 => new Int128(0x00000701A97B150C, 0xF18376A85901BD69),
            47 => new Int128(0x000023084F676940, 0xB7915149BD08B30D),
            48 => new Int128(0x0000AF298D050E43, 0x95D69670B12B7F41),
            49 => new Int128(0x00036BCFC1194751, 0xED30F03375D97C45),
            50 => new Int128(0x00111B0EC57E6499, 0xA1F4B1014D3F6D59),
            51 => new Int128(0x00558749DB77F700, 0x29C77506823D22BD),
            52 => new Int128(0x01ABA4714957D300, 0xD0E549208B31ADB1),
            53 => new Int128(0x085A36366EB71F04, 0x147A6DA2B7F86475),
            54 => new Int128(0x29C30F1029939B14, 0x6664242D97D9F649),
            _ => throw OutOfTable(nameof(FiveAsWide), n, 54),
        };
    }

    private static ArgumentOutOfRangeException OutOfTable(string method, int n, int max) =>
        new(nameof(n), n, $"Pow10.{method}: the exponent must be in 0..{max}; a wider power does not fit the Int128 carrier "
            + "and a negative one is not an integer, so the caller handles that case where the scale is known");
}
