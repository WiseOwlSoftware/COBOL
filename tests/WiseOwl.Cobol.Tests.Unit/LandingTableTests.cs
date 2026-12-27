// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// One value, one content of the receiver, whatever carried it there (<see cref="FixedPointStore"/>): every form a value arrives in against every kind of
/// fixed-point receiver, at each boundary of a carrier and one unit either side, of both signs, checked and unchecked.
/// <para>The expected content is <see cref="Expected"/>'s, integer arithmetic over the rules and nothing of the runtime: the value rounded at the receiver's scale
/// (§2023:14.7.4.3), its magnitude for an unsigned receiver (§2023:14.9.25.4 GR6d.2.b), a size error outside the capacity (§2023:14.7.5 case 3), and without a check the
/// low-order digits or the low-order bits (docs/conformance DOC-A.1-70, DOC-A.1-208).</para>
/// </summary>
public sealed class LandingTableTests
{
    /// <summary>A receiver: its description, and what the expectation reads of it.</summary>
    private sealed record Receiver(string Name, NumProfile Profile, int Digits, int Scale, bool Signed, int Bits);

    /// <summary>One form a value (an integer × 10^-scale) arrives in: which values it holds, and each landing of them.</summary>
    private sealed record Form(string Name, Func<BigInteger, int, bool> Holds, Func<BigInteger, int, NumProfile, CobolRounding, Int128> Store,
        Func<BigInteger, int, NumProfile, CobolRounding, Int128?> TryStore);

    private static readonly BigInteger P127 = BigInteger.One << 127, P128 = BigInteger.One << 128;

    private static NumProfile Profile(int digits, int scale, bool signed, NumericTruncation truncation = NumericTruncation.DigitCount,
        NumericByteForm form = NumericByteForm.Zoned, int bytes = 0) =>
        new() { Digits = digits, FractionDigits = scale, Signed = signed, Truncation = truncation, ByteForm = form, StorageLength = bytes };

    private static IEnumerable<Receiver> Receivers()
    {
        foreach (bool signed in new[] { true, false })
        {
            foreach (var (digits, scale) in new[] { (18, 0), (31, 0), (31, 9), (31, 30), (5, 2) })
            {
                string shape = $"{(signed ? "S" : "")}9({digits}) scale {scale}";
                yield return new($"DISPLAY {shape}", Profile(digits, scale, signed), digits, scale, signed, 0);
                yield return new($"PACKED {shape}", Profile(digits, scale, signed, NumericTruncation.PackedDecimal, NumericByteForm.Packed, digits / 2 + 1), digits, scale, signed, 0);
                yield return new($"COMP {shape}", Profile(digits, scale, signed, NumericTruncation.DigitCount, NumericByteForm.Binary, digits <= 18 ? 8 : 16), digits, scale, signed, 0);
            }
            foreach (var (digits, bytes, scale) in new[] { (3, 1, 0), (5, 2, 0), (9, 4, 0), (18, 8, 0), (18, 8, 17), (31, 16, 0), (31, 16, 9), (31, 16, 30) })
                yield return new($"COMP-5 {(signed ? "S" : "")}9({digits}) scale {scale}, {bytes} bytes",
                    Profile(digits, scale, signed, NumericTruncation.BinaryCapacity, NumericByteForm.Binary, bytes), digits, scale, signed, 8 * bytes);
        }
    }

    private static Int128? Tried(bool stored, Int128 content) => stored ? content : null;

    private static Int128? Caught(Func<Int128> landing)
    {
        try { return landing(); }
        catch (CobolSizeError) { return null; }
    }

    /// <summary>What a kernel that lands at the receiver's scale is told of a native binary receiver, as the compiler tells it.</summary>
    private static int LowOrderBits(in NumProfile p) => p.Truncation == NumericTruncation.BinaryCapacity ? 8 * p.StorageLength : 0;

    private static bool IsUnsignedWide(in NumProfile p) => p.Truncation == NumericTruncation.BinaryCapacity && !p.Signed && p.StorageLength == 16;

    private static readonly Form[] Forms =
    [
        new("Int128", (n, _) => n >= -P127 && n < P127, (n, s, p, m) => FixedPointStore.Store((Int128)n, s, p, m),
            (n, s, p, m) => Tried(FixedPointStore.TryStore((Int128)n, s, p, m, out var v), v)),
        new("UInt128", (n, _) => n >= 0 && n < P128, (n, s, p, m) => FixedPointStore.StoreU((UInt128)n, s, p, m),
            (n, s, p, m) => Tried(FixedPointStore.TryStoreU((UInt128)n, s, p, m, out var v), v)),
        new("CobolDec", (n, _) => FitsSdidi(n), (n, s, p, m) => FixedPointStore.Store(Dec(n, s), p, m),
            (n, s, p, m) => Tried(FixedPointStore.TryStore(Dec(n, s), p, m, out var v), v)),
        new("binary64", (n, s) => s == 0 && (BigInteger)(double)n == n, (n, s, p, m) => FixedPointStore.StoreReal((double)n, FloatKind.Standard, p, m),
            (n, s, p, m) => Tried(FixedPointStore.TryStoreReal((double)n, FloatKind.Standard, p, m, out var v), v)),
        new("approximation", (n, s) => s == 0 && IsShortest(n), (n, s, p, m) => FixedPointStore.StoreReal((double)n, FloatKind.Approximation, p, m),
            (n, s, p, m) => Tried(FixedPointStore.TryStoreReal((double)n, FloatKind.Approximation, p, m, out var v), v)),
        new("CobolExact", (_, _) => true, (n, s, p, m) => Transferred(Exact(n, s), p, m, false), (n, s, p, m) => Caught(() => Transferred(Exact(n, s), p, m, true))),
        new("quotient of two items", (n, _) => n >= -P127 && n < P127, (n, s, p, m) => Quotient(n, s, p, m, false), (n, s, p, m) => Caught(() => Quotient(n, s, p, m, true))),
    ];

    private static (BigInteger Significand, int Zeros) WithoutZeros(BigInteger n)
    {
        int zeros = 0;
        while (n != 0 && n % 10 == 0) { n /= 10; zeros++; }
        return (n, zeros);
    }

    private static CobolDec Dec(BigInteger n, int scale)
    {
        var (significand, zeros) = WithoutZeros(n);
        return new CobolDec((Int128)significand, zeros - scale);
    }

    /// <summary>Has the value at most the SDIDI's 34 significant digits?</summary>
    private static bool FitsSdidi(BigInteger n) => BigInteger.Abs(WithoutZeros(n).Significand) < BigInteger.Pow(10, 34);

    /// <summary>Is the decimal <paramref name="n"/> the shortest one of its binary64?</summary>
    private static bool IsShortest(BigInteger n) =>
        BigInteger.Parse(((double)n).ToString("E16", System.Globalization.CultureInfo.InvariantCulture), System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture) == n
        && n % BigInteger.Pow(10, 24) == 0;

    /// <summary>The value as a product of exact operands makes it.</summary>
    private static CobolExact Exact(BigInteger n, int scale)
    {
        BigInteger ten30 = BigInteger.Pow(10, 30);
        var high = BigInteger.DivRem(n, ten30, out var low);
        return CobolExact.Add(CobolExact.Mul(CobolExact.From((Int128)high, 0), CobolExact.From((Int128)ten30, scale)), CobolExact.From((Int128)low, scale));
    }

    /// <summary>The transfer the compiler writes for an exact value: the magnitude, the low-order bits or the carrier, then the store.</summary>
    private static Int128 Transferred(CobolExact v, in NumProfile p, CobolRounding m, bool check) =>
        IsUnsignedWide(p) ? Stored(v.ToUnscaledMagnitude(p.FractionScale, m, check), p, m, check)
        : LowOrderBits(p) is > 0 and var bits && !check ? FixedPointStore.Store(v.ToUnscaledBits(p.FractionScale, m, bits), p.FractionScale, p, m)
        : Stored(v.ToUnscaled(p.FractionScale, m, check), p, m, check);

    private static Int128 Stored(UInt128 u, in NumProfile p, CobolRounding m, bool check) =>
        check ? FixedPointStore.StoreUOrRaise(u, p.FractionScale, p, m) : FixedPointStore.StoreU(u, p.FractionScale, p, m);

    private static Int128 Stored(Int128 u, in NumProfile p, CobolRounding m, bool check) =>
        check ? FixedPointStore.StoreOrRaise(u, p.FractionScale, p, m) : FixedPointStore.Store(u, p.FractionScale, p, m);

    /// <summary>The value as n / 1, landed as the compiler lands a final quotient of two Int128 operands.</summary>
    private static Int128 Quotient(BigInteger n, int scale, in NumProfile p, CobolRounding m, bool check) =>
        IsUnsignedWide(p) ? Stored(CobolExact.QuotientMagnitudeAtScale(CobolExact.From((Int128)n, scale), CobolExact.From(1, 0), p.FractionScale, m, check), p, m, check)
        : Stored(CobolNum.Divide((Int128)n, scale, 1, 0, p.FractionScale, m, check, check ? 0 : LowOrderBits(p)), p, m, check);

    /// <summary>The content of the receiver, as the store returns it (an unsigned 16-byte container's is its bits); null for a size error.</summary>
    private static Int128? Expected(BigInteger n, int scale, Receiver r, CobolRounding mode, bool check)
    {
        BigInteger landed = scale <= r.Scale ? n * BigInteger.Pow(10, r.Scale - scale) : Rounded(n, BigInteger.Pow(10, scale - r.Scale), mode);
        BigInteger magnitude = BigInteger.Abs(landed), limit = r.Bits == 0 ? BigInteger.Pow(10, r.Digits) : BigInteger.One << (r.Signed ? r.Bits - 1 : r.Bits);
        bool holds = magnitude < limit || (r.Signed && r.Bits > 0 && landed == -limit);
        if (!holds && check) return null;
        BigInteger content = holds ? (r.Signed ? landed : magnitude)
            : r.Bits == 0 ? (r.Signed ? BigInteger.Remainder(landed, limit) : magnitude % limit)
            : r.Signed ? Residue(landed, r.Bits) : magnitude % limit;
        return content > (BigInteger)Int128.MaxValue ? (Int128)(content - P128) : (Int128)content;
    }

    private static BigInteger Residue(BigInteger n, int bits)
    {
        BigInteger modulus = BigInteger.One << bits, r = ((n % modulus) + modulus) % modulus;
        return r >= modulus / 2 ? r - modulus : r;
    }

    /// <summary>Every rounding that stores an inexact value; PROHIBITED stores none (<see cref="AProhibitedRounding_IsRefused"/>).</summary>
    private static readonly CobolRounding[] Modes = [.. Enum.GetValues<CobolRounding>().Where(m => m != CobolRounding.Prohibited)];

    private static BigInteger Rounded(BigInteger n, BigInteger d, CobolRounding mode)
    {
        BigInteger q = BigInteger.DivRem(BigInteger.Abs(n), d, out var rem);
        bool up = mode switch
        {
            CobolRounding.Truncation => false,
            CobolRounding.AwayFromZero => !rem.IsZero,
            CobolRounding.NearestAwayFromZero => rem * 2 >= d,
            CobolRounding.NearestTowardZero => rem * 2 > d,
            CobolRounding.NearestEven => rem * 2 > d || (rem * 2 == d && !q.IsEven),
            CobolRounding.TowardGreater => !rem.IsZero && n.Sign > 0,
            CobolRounding.TowardLesser => !rem.IsZero && n.Sign < 0,
            _ => throw new ArgumentOutOfRangeException(nameof(mode)),
        };
        return (up ? q + 1 : q) * n.Sign;
    }

    private static IEnumerable<BigInteger> Values()
    {
        BigInteger Ten(int n) => BigInteger.Pow(10, n);
        BigInteger[] edges = [0, Ten(5), BigInteger.One << 8, BigInteger.One << 16, BigInteger.One << 31, BigInteger.One << 32, BigInteger.One << 63, BigInteger.One << 64, P127, P128,
            Ten(18), Ten(21), Ten(30), Ten(31), Ten(33), Ten(37), Ten(38), 2 * Ten(38), 3 * Ten(38), Ten(39), 2 * Ten(39), Ten(47), 12345678901234567 * Ten(23), (BigInteger.One << 130) + 5];
        return edges.SelectMany(e => new[] { e - 1, e, e + 1 }).SelectMany(v => new[] { v, -v }).Distinct();
    }

    /// <summary>⛔ EVERY FORM, EVERY RECEIVER, EVERY BOUNDARY.</summary>
    [Fact]
    public void AValueLands_TheSame_FromEveryForm()
    {
        var reached = new Dictionary<string, int>();
        var wrong = new List<string>();
        foreach (var form in Forms)
            foreach (var receiver in Receivers())
                foreach (int scale in new[] { 0, 2, 9, 31 })
                    foreach (var n in Values().Where(v => form.Holds(v, scale)))
                        foreach (var mode in Modes)
                        {
                            reached[form.Name] = reached.GetValueOrDefault(form.Name) + 1;
                            string what = $"{form.Name} {n} scale {scale} into {receiver.Name}, {mode}";
                            Int128? kept = Expected(n, scale, receiver, mode, check: false), stored = form.Store(n, scale, receiver.Profile, mode);
                            if (kept != stored) wrong.Add($"{what}: {stored}, not {kept}");
                            Int128? taken = Expected(n, scale, receiver, mode, check: true), tried = form.TryStore(n, scale, receiver.Profile, mode);
                            if (taken != tried) wrong.Add($"{what}, checked: {tried?.ToString() ?? "a size error"}, not {taken?.ToString() ?? "a size error"}");
                        }
        Assert.True(wrong.Count == 0, $"{wrong.Count} landings:\n" + string.Join("\n", wrong.Take(20)));
        Assert.Equal(Forms.Length, reached.Count(r => r.Value > 100));
    }

    /// <summary>The same table for an argument of an activation (§2023:14.2.3 GR9, GR10: "a COMPUTE statement without the ROUNDED phrase"), whichever native cell it crosses in.</summary>
    [Fact]
    public void AnArgumentLands_AsTheStatementStoresIt()
    {
        var wrong = new List<string>();
        foreach (var receiver in Receivers())
            foreach (int scale in new[] { 0, 9 })
                foreach (var n in Values())
                    foreach (bool check in new[] { false, true })
                    {
                        var sender = Profile(38, scale, true);
                        var cells = new List<ManagedPointer>();
                        if (n >= -P127 && n < P127) cells.Add(ManagedPointer<Int128>.Cell((Int128)n));
                        if (n >= 0 && n < P128) cells.Add(ManagedPointer<UInt128>.Cell((UInt128)n));
                        foreach (var cell in cells)
                        {
                            var argument = new CobolArg(CobolPassMode.Value, cell, sender);
                            Int128? want = Expected(n, scale, receiver, CobolRounding.Truncation, check);
                            Int128? got = Caught(() => NumericLanding.LandScalar(argument, receiver.Profile, check)!.Value);
                            if (want != got) wrong.Add($"{cell.GetType().Name} {n} scale {scale} into {receiver.Name}, checked {check}: {got}, not {want}");
                        }
                    }
        Assert.True(wrong.Count == 0, $"{wrong.Count} landings:\n" + string.Join("\n", wrong.Take(20)));
    }

    /// <summary>A binary64 with a fraction, in every mode: the content of a FLOAT-BINARY item lands from its exact value, that of a FLOAT-LONG item and a function's value from the
    /// shortest decimal (docs/conformance D-FLOAT-TO-FIXED).</summary>
    [Fact]
    public void AFractionInBinary64_LandsFromItsDecimal()
    {
        // each value with its shortest decimal, digits × 10^-scale; ties at one, two and nine places among them
        (double Value, long Digits, int Scale)[] values =
        [
            (0.1, 1, 1), (0.5, 5, 1), (1.5, 15, 1), (2.5, 25, 1), (0.125, 125, 3), (0.375, 375, 3), (1.005, 1005, 3), (2.675, 2675, 3), (999.995, 999995, 3), (99999.5, 999995, 1),
            (0.29, 29, 2), (1.1, 11, 1), (1234.5678, 12345678, 4), (0.0009765625, 9765625, 10), (1.7320508075688772, 17320508075688772, 16), (0.3333333333333333, 3333333333333333, 16),
        ];
        var wrong = new List<string>();
        foreach (var (value, digits, scale) in values)
        {
            Assert.Equal(value, double.Parse($"{digits}E-{scale}", System.Globalization.CultureInfo.InvariantCulture));
            // the exact value: significand / 2^k = significand × 5^k × 10^-k
            long bits = BitConverter.DoubleToInt64Bits(value);
            int k = 1075 - (int)(bits >> 52);
            BigInteger exact = ((bits & ((1L << 52) - 1)) | (1L << 52)) * BigInteger.Pow(5, k);
            foreach (int sign in new[] { 1, -1 })
                foreach (var receiver in Receivers())
                    foreach (var mode in Modes)
                        foreach (var (kind, n, s) in new[] { (FloatKind.Standard, exact, k), (FloatKind.Long, digits, scale), (FloatKind.Approximation, (BigInteger)digits, scale) })
                        {
                            string what = $"{kind} {sign * value:R} into {receiver.Name}, {mode}";
                            Int128? kept = Expected(sign * n, s, receiver, mode, check: false), stored = FixedPointStore.StoreReal(sign * value, kind, receiver.Profile, mode);
                            if (kept != stored) wrong.Add($"{what}: {stored}, not {kept}");
                            Int128? taken = Expected(sign * n, s, receiver, mode, check: true);
                            Int128? tried = Tried(FixedPointStore.TryStoreReal(sign * value, kind, receiver.Profile, mode, out var v), v);
                            if (taken != tried) wrong.Add($"{what}, checked: {tried?.ToString() ?? "a size error"}, not {taken?.ToString() ?? "a size error"}");
                        }
        }
        Assert.True(wrong.Count == 0, $"{wrong.Count} landings:\n" + string.Join("\n", wrong.Take(20)));
    }

    /// <summary>A value with no digits (docs/conformance DOC-A.1-70): an infinity and a NaN store zero without a check; checked, an infinity is a size error and a NaN stores zero.</summary>
    [Theory]
    [InlineData(double.PositiveInfinity, true)]
    [InlineData(double.NegativeInfinity, true)]
    [InlineData(double.NaN, false)]
    public void AValueWithNoDigits(double value, bool sizeError)
    {
        foreach (var receiver in Receivers())
            foreach (var kind in Enum.GetValues<FloatKind>())
            {
                Assert.Equal(0, FixedPointStore.StoreReal(value, kind, receiver.Profile, CobolRounding.Truncation));
                Assert.Equal(!sizeError, FixedPointStore.TryStoreReal(value, kind, receiver.Profile, CobolRounding.Truncation, out var stored));
                Assert.Equal(0, stored);
            }
    }

    /// <summary>ROUNDED MODE IS PROHIBITED (§2023:14.7.4.3 GR7): a binary64 the receiver cannot represent exactly is refused with or without a check, one it can is stored.</summary>
    [Fact]
    public void AProhibitedRounding_IsRefused()
    {
        var item = Profile(5, 1, true);
        Assert.False(FixedPointStore.TryStoreReal(2.25, FloatKind.Standard, item, CobolRounding.Prohibited, out _));
        Assert.True(Assert.Throws<CobolSizeError>(() => FixedPointStore.StoreReal(2.25, FloatKind.Standard, item, CobolRounding.Prohibited)).IsProhibitedInexact);
        Assert.Equal(25, FixedPointStore.StoreReal(2.5, FloatKind.Standard, item, CobolRounding.Prohibited));
        Assert.Throws<CobolSizeError>(() => FixedPointStore.StoreReal(100000.0, FloatKind.Standard, item, CobolRounding.Prohibited));
    }
}
