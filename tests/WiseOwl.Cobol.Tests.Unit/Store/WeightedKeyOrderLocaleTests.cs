// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ A LOCALE-BASED WEIGHTED KEY ORDER IS THE DECODED ORDER, COMPUTED WITH NO STRING PER COMPARISON AND ITS PROBE PREPARED
/// ONCE PER SEARCH. Under a locale sequence (§2023:8.8.4.2.11) <see cref="WeightedKeyOrder"/> decodes a key
/// into a buffer and finds its collation key by its characters, and <see cref="IKeyOrder.Prepare"/> keys a search's probe
/// once. Its answer must be the one its rule states: the channel bytes decoded (<see cref="FileCharacterSet.FromChannel"/>)
/// and compared by the sequence's own <see cref="CobolCollation.Compare"/>, the expected sign here computed on strings
/// independently of the buffer, the table and the cache. The prepared probe of every order that composes this one (an
/// alternate tree's, a transaction's holdings) must answer what the order's <see cref="IKeyOrder.Compare"/> answers.
/// </summary>
[Collection("process-globals")]   // resolves locales, which read WISEOWL_COBOL_CLDR_DIR / WISEOWL_COBOL_COLLATION_DIR
public sealed class WeightedKeyOrderLocaleTests
{
    private const int KeyLength = 6;

    /// <summary>An ordinal whose eight big-endian bytes are "abcabca" and then a small count.</summary>
    private const ulong Letters = 0x6162636162636100UL;

    /// <summary>Latin-1 channel bytes a locale orders unlike their codes: case and accent variants (secondary and tertiary
    /// differences under a primary one), the Czech "ch" contraction's letters, and the space the operand rule trims.</summary>
    private static readonly byte[] Alphabet = [0x20, (byte)'a', (byte)'b', (byte)'c', (byte)'h', (byte)'A', (byte)'H', 0xE1, 0xC1];

    public static TheoryData<string> Locales => ["root", "cs"];

    private static CobolCollation Sequence(string locale) => new LocaleCollation(locale).Snapshot();

    /// <summary>The rule on strings: decode each key, then the sequence's comparison.</summary>
    private static int Expected(CobolCollation collation, ReadOnlySpan<byte> left, ReadOnlySpan<byte> right) =>
        Math.Sign(collation.Compare(
            FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(left), null),
            FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(right), null)));

    [Theory]
    [MemberData(nameof(Locales))]
    public void Every_comparison_and_every_prepared_probe_has_the_sign_the_decoded_rule_gives(string locale)
    {
        var collation = Sequence(locale);
        var order = new WeightedKeyOrder(null, collation, KeyLength);
        var random = new Random(6552);
        int prefixes = 0;
        for (int n = 0; n < 2000; n++)
        {
            byte[] left = Key(random), right = Key(random);
            int expected = Expected(collation, left, right);
            Assert.Equal(expected, Math.Sign(order.Compare(left, right)));
            Assert.Equal(expected, Math.Sign(order.Prepare(right, prefix: false)!.Against(left)));
            if (right.Length == 0) continue;
            byte[] probe = right[..random.Next(1, right.Length + 1)];
            int truncated = Expected(collation, left.AsSpan(0, Math.Min(left.Length, probe.Length)), probe);
            Assert.Equal(truncated, Math.Sign(order.ComparePrefix(left, probe)));
            Assert.Equal(truncated, Math.Sign(order.Prepare(probe, prefix: true)!.Against(left)));
            prefixes++;
        }
        Assert.True(prefixes > 1500, $"{prefixes} prefix comparisons");
    }

    [Theory]
    [MemberData(nameof(Locales))]
    public void The_composite_and_holdings_orders_prepare_the_probe_their_compare_would_compare(string locale)
    {
        var key = new WeightedKeyOrder(null, Sequence(locale), KeyLength);
        var composite = new CompositeKeyOrder(key);
        var holdings = new HoldingsKeyOrder(key, [key]);
        var random = new Random(6553);
        for (int n = 0; n < 1000; n++)
        {
            // Ordinals whose bytes are letters, so a key part compared with any of them would answer differently.
            byte[] left = CompositeKeyOrder.Compose(Key(random), Letters + (ulong)random.Next(3));
            byte[] right = CompositeKeyOrder.Compose(Key(random), Letters + (ulong)random.Next(3));
            Assert.Equal(Math.Sign(composite.Compare(left, right)), Math.Sign(composite.Prepare(right, prefix: false)!.Against(left)));
            byte[] partial = right[..random.Next(0, right.Length - CompositeKeyOrder.OrdinalBytes + 1)];
            Assert.Equal(Math.Sign(composite.ComparePrefix(left, partial)), Math.Sign(composite.Prepare(partial, prefix: true)!.Against(left)));

            byte[] a = Holding(random), b = Holding(random);
            var prepared = holdings.Prepare(b, prefix: false);
            if (b[0] == TransactionKeys.ValueKind && b[6] == 1) Assert.Null(prepared);   // a key with no order: its bytes
            else Assert.Equal(Math.Sign(holdings.Compare(a, b)), Math.Sign(prepared!.Against(a)));
        }
    }

    [Fact]
    public void A_positional_order_compares_the_probe_bytes_as_they_are()
    {
        Assert.Null(new WeightedKeyOrder(null, null, KeyLength).Prepare("AB"u8, prefix: false));
        Assert.Null(new WeightedKeyOrder(null, BTreeModelTests.ReversedAlphabet(), KeyLength).Prepare("AB"u8, prefix: true));
        Assert.Null(new CompositeKeyOrder(KeyOrders.Ordinal).Prepare(CompositeKeyOrder.Compose("AB"u8, 1), prefix: false));
        Assert.Null(HoldingsKeyOrder.RecordNumbers.Prepare(TransactionKeys.Record(KeyOrders.RecordNumberKey(7)), prefix: false));
    }

    [Theory]
    [MemberData(nameof(Locales))]
    public void A_comparison_of_cached_keys_allocates_nothing(string locale)
    {
        var order = new WeightedKeyOrder(null, Sequence(locale), KeyLength);
        byte[] left = [(byte)'a', 0xE1, (byte)'c', (byte)'h', 0x20], right = [(byte)'a', (byte)'a', (byte)'c', (byte)'h'];
        var probe = order.Prepare(right, prefix: false)!;
        var partial = order.Prepare(right.AsSpan(0, 2), prefix: true)!;
        int sum = order.Compare(left, right) + probe.Against(left) + partial.Against(left) + order.ComparePrefix(left, right.AsSpan(0, 2));
        long before = GC.GetAllocatedBytesForCurrentThread();
        for (int i = 0; i < 1000; i++)
            sum += order.Compare(left, right) + probe.Against(left) + partial.Against(left) + order.ComparePrefix(left, right.AsSpan(0, 2));
        long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.NotEqual(0, sum);
        Assert.Equal(0, allocated);
    }

    [Fact]
    public void A_probe_or_stored_key_longer_than_the_record_key_is_refused()
    {
        var order = new WeightedKeyOrder(null, Sequence("root"), 2);
        Assert.Throws<ArgumentException>(() => order.Prepare("abc"u8, prefix: false));
        var probe = order.Prepare("ab"u8, prefix: false)!;
        Assert.Throws<ArgumentException>(() => probe.Against("abc"u8));
    }

    private static byte[] Key(Random random)
    {
        var key = new byte[random.Next(0, KeyLength + 1)];
        for (int i = 0; i < key.Length; i++) key[i] = Alphabet[random.Next(Alphabet.Length)];
        return key;
    }

    /// <summary>A holding key of either kind: a record identity, or a value of alternate key 0 or 1 (1 has no order of its
    /// own, so it compares as bytes).</summary>
    private static byte[] Holding(Random random) =>
        TransactionKeys.In((uint)random.Next(1, 3), random.Next(3) switch
        {
            0 => TransactionKeys.Record(Key(random)),
            1 => TransactionKeys.Value(0, Key(random)),
            _ => TransactionKeys.Value(1, Key(random)),
        });
}
